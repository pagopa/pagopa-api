# Identify the FDR specifications requiring payDate normalization.
def is_fdr_spec:
  $filename == "fdr_psp.json" or
  $filename == "fdr_organization.json";

# Check whether payDate has the expected schema structure.
def has_normalizable_pay_date:
  try (
    (.components.schemas.Payment.properties.payDate.type == "string")
    and
    (.components.schemas.Payment.properties.payDate.format == "date-time")
    and
    (.components.schemas.Payment.properties.payDate.example | type == "string")
  ) catch false;

# Preserve the existing filtering of non-public endpoints.
.paths |= with_entries(
  select(.key != "/info" and (.key | contains("/internal") | not))
)
| if is_fdr_spec then
    if has_normalizable_pay_date then
      .components.schemas.Payment.properties.payDate.example |=
        (.[0:10] + "T00:00:00Z")
    else
      . as $spec
      | (
          "::warning::FDR payDate normalization skipped for "
          + $filename
          + ": expected Payment.payDate schema or string example not found."
          + "\n"
        )
      | stderr
      | $spec
    end
  else
    .
  end
