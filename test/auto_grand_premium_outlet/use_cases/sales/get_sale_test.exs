defmodule AutoGrandPremiumOutlet.UseCases.Sales.GetSaleTest do
  use ExUnit.Case, async: true

  alias AutoGrandPremiumOutlet.UseCases.Sales.GetSale
  alias AutoGrandPremiumOutlet.Domain.Sale

  defmodule SaleRepoFound do
    def get("sale-1") do
      {:ok,
       %Sale{
         id: "sale-1",
         vehicle_id: "vehicle-1",
         buyer_cpf: "12345678901",
         status: :initiated,
         inserted_at: ~U[2025-12-29 12:00:00Z],
         updated_at: nil
       }}
    end
  end

  defmodule SaleRepoNotFound do
    def get(_), do: {:error, :not_found}
  end

  defmodule SaleRepoExplicitNotFound do
    def get(_), do: {:error, :sale_not_found}
  end

  describe "execute/2" do
    test "returns sale when repo finds by id", _context do
      assert {:ok, %Sale{id: "sale-1"}} = GetSale.execute("sale-1", SaleRepoFound)
    end

    test "returns :sale_not_found when repo returns :not_found", _context do
      assert {:error, :sale_not_found} = GetSale.execute("missing", SaleRepoNotFound)
    end

    test "returns :sale_not_found when repo already returns :sale_not_found", _context do
      assert {:error, :sale_not_found} =
               GetSale.execute("missing", SaleRepoExplicitNotFound)
    end
  end
end