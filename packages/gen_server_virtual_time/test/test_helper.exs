# Exclude diagram generation tests by default to avoid generating HTML files
# Run them explicitly with: mix test --include diagram_generation
# Exclude slow tests by default (they can be run with: mix test --include slow)
# Laws are Lean-checked proofs and need Elan; run them with: mix test --only laws
ExUnit.start(exclude: [:diagram_generation, :slow, :laws])

# Configure JUnit formatter for CI
if System.get_env("CI") do
  ExUnit.configure(
    formatters: [JUnitFormatter, ExUnit.CLIFormatter],
    slowest: 10
  )
end
