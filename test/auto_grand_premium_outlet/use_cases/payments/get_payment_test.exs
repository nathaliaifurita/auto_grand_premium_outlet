defmodule AutoGrandPremiumOutlet.UseCases.Payments.GetPaymentTest do
  use ExUnit.Case, async: true

  alias AutoGrandPremiumOutlet.UseCases.Payments.GetPayment
  alias AutoGrandPremiumOutlet.Domain.Payment

  defmodule PaymentRepoFound do
    def get_by_payment_code("PAY-OK") do
      {:ok,
       %Payment{
         id: "pay-1",
         payment_code: "PAY-OK",
         sale_id: "sale-1",
         amount: 120_000,
         payment_status: :in_process,
         inserted_at: ~U[2025-12-29 12:00:00Z],
         updated_at: nil
       }}
    end
  end

  defmodule PaymentRepoNotFound do
    def get_by_payment_code(_), do: {:error, :not_found}
  end

  defmodule PaymentRepoExplicitNotFound do
    def get_by_payment_code(_), do: {:error, :payment_not_found}
  end

  describe "execute/2" do
    test "returns payment when repo finds by payment_code", _context do
      assert {:ok, %Payment{payment_code: "PAY-OK"}} =
               GetPayment.execute("PAY-OK", PaymentRepoFound)
    end

    test "returns :payment_not_found when repo returns :not_found", _context do
      assert {:error, :payment_not_found} =
               GetPayment.execute("missing", PaymentRepoNotFound)
    end

    test "returns :payment_not_found when repo already returns :payment_not_found", _context do
      assert {:error, :payment_not_found} =
               GetPayment.execute("missing", PaymentRepoExplicitNotFound)
    end
  end
end