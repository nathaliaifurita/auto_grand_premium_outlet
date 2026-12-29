defmodule HitlQaDocsIntegrityTest do
  use ExUnit.Case, async: true

  alias AutoGrandPremiumOutlet.Test.Support.HitlQaDocsIntegrity, as: Integrity

  @pack_dir "docs/qa-ai-context"

  @required_root_files [
    ".cursor/rules/qa-ai-testing.mdc",
    "copilot-instructions.md",
    ".github/pull_request_template.md"
  ]

  @required_pack_files [
    "repo-tree.md",
    "exemplar-test.md",
    "routes-summary.md",
    "naming-conventions.md",
    "how-we-mock.md",
    "openapi-excerpt.yaml",
    "phase1-verification.md",
    "phase2-trial-record.md",
    "phase3-daily-workflow.md",
    "phase4-mutation-audit.md",
    "phase4-audit-record.md",
    "phase5-ci-triage.md",
    "phase5-triage-record.md",
    "docs-integrity-audit.md"
  ]

  @phase4_audited_tests [
    {"test/auto_grand_premium_outlet/use_cases/payments/get_payment_test.exs",
     "returns payment when repo finds by payment_code"},
    {"test/auto_grand_premium_outlet/use_cases/payments/get_payment_test.exs",
     "returns :payment_not_found when repo returns :not_found"},
    {"test/auto_grand_premium_outlet/use_cases/payments/get_payment_test.exs",
     "returns :payment_not_found when repo already returns :payment_not_found"},
    {"test/auto_grand_premium_outlet/use_cases/sales/get_sale_test.exs",
     "returns sale when repo finds by id"},
    {"test/auto_grand_premium_outlet/use_cases/sales/get_sale_test.exs",
     "returns :sale_not_found when repo returns :not_found"},
    {"test/auto_grand_premium_outlet/use_cases/sales/get_sale_test.exs",
     "returns :sale_not_found when repo already returns :sale_not_found"}
  ]

  @repo_tree_dirs [
    "lib/auto_grand_premium_outlet/domain",
    "lib/auto_grand_premium_outlet/use_cases",
    "lib/auto_grand_premium_outlet/infra",
    "lib/auto_grand_premium_outlet_web/controllers",
    "test/support"
  ]

  describe "A — inventory" do
    test "required HITL QA files exist" do
      for path <- @required_root_files ++ Enum.map(@required_pack_files, &Path.join(@pack_dir, &1)) do
        assert Integrity.file_exists?(path), "missing #{path}"
      end
    end

    test "copilot-instructions.md points at rules and context pack paths that exist" do
      body = Integrity.read("copilot-instructions.md")

      assert body =~ ".cursor/rules/qa-ai-testing.mdc"
      assert body =~ "docs/qa-ai-context/"
      assert Integrity.file_exists?(".cursor/rules/qa-ai-testing.mdc")
      assert Integrity.file_exists?("docs/qa-ai-context/README.md")

      if body =~ "phase3-daily-workflow.md" do
        assert Integrity.file_exists?("docs/qa-ai-context/phase3-daily-workflow.md")
      end
    end

    test "README indexes every pack file and has no orphans" do
      readme = Integrity.read(Path.join(@pack_dir, "README.md"))
      linked = Integrity.extract_markdown_local_links(readme) |> MapSet.new()

      for file <- @required_pack_files do
        assert MapSet.member?(linked, file),
               "README.md must link ./#{file} (table or prose)"
      end

      pack_entries =
        Path.join(Integrity.project_root(), @pack_dir)
        |> File.ls!()
        |> Enum.filter(&(String.ends_with?(&1, [".md", ".yaml"]) && &1 != "README.md"))

      for entry <- pack_entries do
        assert MapSet.member?(linked, entry),
               "orphan pack file not linked from README: #{entry}"
      end
    end

    test "PR template includes HITL and Phase 4 audit lines" do
      body = Integrity.read(".github/pull_request_template.md")

      assert body =~ "AI-assisted"
      assert body =~ "Phase 4"
      assert body =~ "phase4-mutation-audit" or body =~ "phase4-audit-record"
    end
  end

  describe "B — pointers resolve" do
    test "exemplar-test.md test paths exist on disk" do
      markdown = Integrity.read(Path.join(@pack_dir, "exemplar-test.md"))

      for path <- Integrity.extract_test_paths_from_markdown(markdown) do
        assert Integrity.file_exists?(path), "exemplar path missing: #{path}"
      end
    end

    test "phase2-trial-record.md references get_payment and get_sale test files" do
      markdown = Integrity.read(Path.join(@pack_dir, "phase2-trial-record.md"))

      assert markdown =~ "get_payment_test.exs"
      assert markdown =~ "get_sale_test.exs"

      phase2_paths =
        markdown
        |> Integrity.extract_test_paths_from_markdown()
        |> Enum.reject(&String.contains?(&1, "..."))

      for path <-
            phase2_paths ++
              [
                "test/auto_grand_premium_outlet/use_cases/payments/get_payment_test.exs",
                "test/auto_grand_premium_outlet/use_cases/sales/get_sale_test.exs"
              ]
          |> Enum.uniq() do
        assert Integrity.file_exists?(path), "phase2 path missing: #{path}"
      end
    end

    test "how-we-mock.md matches Application.put_env and config/test.exs" do
      doc = Integrity.read(Path.join(@pack_dir, "how-we-mock.md"))
      controller = Integrity.read("test/auto_grand_premium_outlet_web/controllers/payment_controller_test.exs")
      config = Integrity.read("config/test.exs")

      assert doc =~ "Application.put_env"
      assert controller =~ "Application.put_env"
      assert config =~ "payment_repo:"
    end
  end

  describe "C — docs vs code sync" do
    test "routes-summary.md matches router.ex API routes" do
      router = Integrity.read("lib/auto_grand_premium_outlet_web/router.ex")
      summary = Integrity.read(Path.join(@pack_dir, "routes-summary.md"))

      from_router = Integrity.parse_router_api_routes(router)
      from_summary = Integrity.parse_routes_summary_api_routes(summary)

      assert MapSet.equal?(from_router, from_summary),
             Integrity.set_diff_message(from_router, from_summary, "router.ex", "routes-summary.md")
    end

    test "openapi-excerpt paths and response codes appear in full openapi.yaml" do
      excerpt = Integrity.read(Path.join(@pack_dir, "openapi-excerpt.yaml"))
      full = Integrity.read("priv/static/swagger/openapi.yaml")

      for path <- Integrity.openapi_excerpt_paths(excerpt) do
        assert full =~ "\n  #{path}:", "full OpenAPI missing path #{path}"

        codes = Integrity.openapi_response_codes_for_path(excerpt, path)
        section = Integrity.openapi_full_section_for_path(full, path)

        for code <- codes do
          assert section =~ "\"#{code}\"" or section =~ "'#{code}'",
                 "full OpenAPI path #{path} missing response #{code}"
        end
      end
    end

    test "repo-tree.md anchor directories exist" do
      for dir <- @repo_tree_dirs do
        assert Integrity.file_exists?(dir), "repo-tree anchor missing: #{dir}"
      end
    end

    test "phase5-ci-triage.md documents Elixir CI workflow" do
      body = Integrity.read(Path.join(@pack_dir, "phase5-ci-triage.md"))

      assert body =~ "Elixir CI"
      assert body =~ ".github/workflows/elixir.yml"
      assert body =~ "mix test"
    end
  end

  describe "C5 — pilot completeness" do
    test "phase4 audit record themes exist as tests in ExUnit files" do
      audit = Integrity.read(Path.join(@pack_dir, "phase4-audit-record.md"))

      assert audit =~ "get_payment_test.exs"
      assert audit =~ "get_sale_test.exs"

      for {file, test_name} <- @phase4_audited_tests do
        source = Integrity.read(file)
        assert source =~ "test \"#{test_name}\"",
               "expected test #{test_name} in #{file}"
      end
    end

    test "elixir.yml triggers pull_request on master and runs mix test" do
      workflow = Integrity.read(".github/workflows/elixir.yml")

      assert workflow =~ "pull_request"
      assert workflow =~ "master"
      assert workflow =~ "mix test"
    end
  end
end