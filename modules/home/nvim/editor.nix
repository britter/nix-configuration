_: {
  flake.modules.homeManager.nvim = {
    programs.nixvim = {
      opts = {
        tabstop = 4;
        softtabstop = 2;
        showtabline = 2;
        expandtab = true;

        smartindent = true;
        shiftwidth = 2;

        # Keep the indentation of wrapped lines (see https://stackoverflow.com/questions/1204149/smart-wrap-in-vim)
        breakindent = true;

        swapfile = false;

        ignorecase = true;
        smartcase = true;

        number = true;
        relativenumber = true;

        termguicolors = true;

        # Enable the sign column to prevent the screen from jumping
        signcolumn = "yes";

        cursorline = true;

        # Remaining lines visible before starting to scroll
        scrolloff = 5;

        list = true;
        listchars = "tab:→·,lead:·,space:·,trail:~,extends:→,precedes:←,nbsp:␣";
      };
      # Show diagnostic as a virtual line but only below the current cursor line
      diagnostic.settings.virtual_lines.current_line = true;
      plugins = {
        nvim-surround.enable = true;
        sleuth.enable = true;
      };
      # Auto-sourced at startup because it lands in nvim's plugin/ dir
      extraFiles."plugin/unescape.lua".source = ./lua/unescape.lua;
      # Open the quickfix window after :make/:grep, but only if there are
      # entries. cwindow closes it again when a rerun comes back clean.
      autoCmd = [
        {
          event = [ "QuickFixCmdPost" ];
          pattern = [ "[^l]*" ];
          command = "cwindow";
        }
      ];
      keymaps = [
        {
          action = "<cmd>split<CR>";
          key = ''<leader>"'';
          mode = [ "n" ];
        }
        {
          action = "<cmd>vsplit<CR>";
          key = "<leader>%";
          mode = [ "n" ];
        }
      ];
    };
  };
}
