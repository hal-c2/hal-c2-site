# Install toolchains (Erlang, Elixir, Node, Bun) and dependencies
mise install && mise run install

# Run the MC and desktop client from a checkout
mise run mc
mise run desktop

# Or build and install both for your user
mise run release:install
