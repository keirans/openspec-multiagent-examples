# Unit Tests

These tests validate the `modules/postgresql/component` module using the native `terraform test` framework. All tests use `mock_provider "aws"` so they run without AWS credentials or real infrastructure.

## Running Tests

From the repository root:

```bash
terraform test
```

Terraform discovers all `.tftest.hcl` files in the `tests/` directory automatically.

## Test Files

| File | Coverage |
|------|----------|
| `nonprod.tftest.hcl` | Validates Non-Production environment defaults (no Multi-AZ, no deletion protection, skip final snapshot) |
| `prod.tftest.hcl` | Validates Production environment defaults (Multi-AZ, deletion protection, backup retention) and explicit override precedence |
| `security.tftest.hcl` | Validates encryption at rest, SSL enforcement, and security group ingress rules |
| `naming.tftest.hcl` | Validates resource naming convention compliance |

## Notes

- These are **unit tests** — they validate plan-time logic only, not apply-time AWS API behaviour.
- Integration tests (requiring real AWS infrastructure) are run separately in the pipeline.
- All tests target the `component` module directly, bypassing the `composite` module's data source lookups.
