-- Prefer tools installed by Nix (user profile) over Mason's binaries.
-- On NixOS, Mason's prebuilt dynamic binaries (lua-language-server,
-- stylua, tree-sitter) cannot run, so Mason's bin directory goes last
-- in PATH and the working Nix versions take precedence.
return {
  {
    "mason-org/mason.nvim",
    opts = {
      PATH = "append",
    },
  },
}
