defmodule GenServerVirtualTimeLaws.MixProject do
  use Mix.Project

  # Repository-only lane, like gen_server_virtual_time_migrate: never published.
  # Lynx builds its Lean runner while it compiles, so this project needs Elan.
  # The library package does not depend on Lynx and builds without a toolchain.
  def project do
    [
      app: :gen_server_virtual_time_laws,
      version: "0.1.0",
      elixir: "~> 1.19",
      start_permanent: false,
      deps: deps()
    ]
  end

  defp deps do
    [
      {:gen_server_virtual_time, path: "../gen_server_virtual_time"},
      {:lynx, "~> 0.2"}
    ]
  end
end
