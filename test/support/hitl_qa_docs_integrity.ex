defmodule AutoGrandPremiumOutlet.Test.Support.HitlQaDocsIntegrity do
  @moduledoc false

  @api_method_re ~r/\|\s*`(GET|POST|PUT|PATCH|DELETE)`\s*\|\s*`(\/api\/[^`]+)`/i
  @router_route_re ~r/^(get|post|put|patch|delete)\s+"([^"]+)"/i
  @test_path_re ~r/(?:\*\*Path:\*\*\s*)?`?(test\/[a-zA-Z0-9_.\/-]+\.exs)`?/
  @test_path_inline_re ~r/(test\/[a-zA-Z0-9_.\/-]+\.exs)/
  @readme_link_re ~r/\]\(\.\/([^)]+)\)/
  @openapi_path_re ~r/^\s{2}(\/[^\s:]+):/

  def project_root, do: File.cwd!()

  def read(relative_path) do
    full = Path.join(project_root(), relative_path)

    case File.read(full) do
      {:ok, body} -> body
      {:error, reason} -> raise "missing or unreadable #{relative_path}: #{inspect(reason)}"
    end
  end

  def file_exists?(relative_path), do: File.exists?(Path.join(project_root(), relative_path))

  def extract_test_paths_from_markdown(markdown) do
    from_bold =
      @test_path_re
      |> Regex.scan(markdown)
      |> Enum.map(fn [_, path] -> path end)

    from_inline =
      @test_path_inline_re
      |> Regex.scan(markdown)
      |> Enum.map(fn [_, path] -> path end)

    (from_bold ++ from_inline) |> Enum.uniq()
  end

  def extract_markdown_local_links(markdown) do
    @readme_link_re
    |> Regex.scan(markdown)
    |> Enum.map(fn [_, name] -> name end)
    |> Enum.uniq()
  end

  def parse_router_api_routes(router_source) do
    router_source
    |> String.split("\n")
    |> Enum.reduce({MapSet.new(), false, []}, fn line, {routes, in_api, seg_stack} ->
      trimmed = String.trim(line)

      cond do
        String.contains?(trimmed, ~s(scope "/api")) ->
          {routes, true, []}

        in_api && Regex.match?(~r/^scope "([^"]+)"/, trimmed) ->
          [_, seg] = Regex.run(~r/^scope "([^"]+)"/, trimmed)

          if seg == "/api" do
            {routes, true, seg_stack}
          else
            {routes, true, seg_stack ++ [String.trim_leading(seg, "/")]}
          end

        in_api && trimmed == "end" && seg_stack != [] ->
          {routes, true, Enum.drop(seg_stack, -1)}

        in_api && trimmed == "end" ->
          {routes, false, []}

        in_api && Regex.match?(@router_route_re, trimmed) ->
          [_, method, path] = Regex.run(@router_route_re, trimmed)
          full = build_api_path(seg_stack, path)
          {MapSet.put(routes, "#{String.upcase(method)} #{full}"), true, seg_stack}

        true ->
          {routes, in_api, seg_stack}
      end
    end)
    |> elem(0)
  end

  defp build_api_path(segments, "/"), do: "/api/" <> Enum.join(segments, "/")

  defp build_api_path(segments, route_path) do
    suffix = String.trim_leading(route_path, "/")
    "/api/" <> Enum.join(segments ++ [suffix], "/")
  end

  def parse_routes_summary_api_routes(summary_markdown) do
    @api_method_re
    |> Regex.scan(summary_markdown)
    |> Enum.map(fn [_, method, path] ->
      "#{String.upcase(method)} #{path}"
    end)
    |> MapSet.new()
  end

  def openapi_excerpt_paths(yaml) do
    yaml
    |> String.split("\n")
    |> Enum.filter(fn line -> Regex.match?(@openapi_path_re, line) end)
    |> Enum.map(fn line ->
      case Regex.run(@openapi_path_re, line) do
        [_, path] -> path
        _ -> nil
      end
    end)
    |> Enum.reject(&is_nil/1)
  end

  def openapi_response_codes_for_path(excerpt_yaml, path) do
    section = slice_openapi_path_section(excerpt_yaml, path)

    ~r/["'](\d{3})["']/
    |> Regex.scan(section)
    |> Enum.map(fn [_, code] -> code end)
    |> Enum.uniq()
  end

  def openapi_full_section_for_path(full_yaml, path) do
    slice_openapi_path_section(full_yaml, path)
  end

  defp slice_openapi_path_section(yaml, path) do
    lines = String.split(yaml, "\n")

    {section, _} =
      Enum.reduce(lines, {[], false}, fn line, {acc, in_path} ->
        cond do
          Regex.match?(~r/^\s{2}#{Regex.escape(path)}:/, line) ->
            {[line], true}

          in_path && Regex.match?(~r/^\s{2}\//, line) ->
            {acc, false}

          in_path && Regex.match?(~r/^[a-zA-Z]/, line) ->
            {acc, false}

          in_path ->
            {[line | acc], true}

          true ->
            {acc, false}
        end
      end)

    section |> Enum.reverse() |> Enum.join("\n")
  end

  def set_diff_message(left_set, right_set, left_label, right_label) do
    only_left = MapSet.difference(left_set, right_set) |> MapSet.to_list() |> Enum.sort()
    only_right = MapSet.difference(right_set, left_set) |> MapSet.to_list() |> Enum.sort()

    """
    #{left_label} only: #{inspect(only_left)}
    #{right_label} only: #{inspect(only_right)}
    """
  end
end