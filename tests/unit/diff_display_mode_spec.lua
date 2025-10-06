-- luacheck: globals expect
require("tests.busted_setup")

describe("Diff Display Mode Configuration", function()
  local config

  local function setup()
    package.loaded["claudecode.config"] = nil
    package.loaded["claudecode.terminal"] = nil
    config = require("claudecode.config")
  end

  before_each(function()
    setup()
  end)

  describe("display_mode validation", function()
    it("should accept 'split' as valid display_mode", function()
      local user_config = {
        diff_opts = {
          display_mode = "split",
          layout = "vertical",
        },
      }

      local success = pcall(function()
        config.apply(user_config)
      end)

      expect(success).to_be_true()
    end)

    it("should accept 'tab' as valid display_mode", function()
      local user_config = {
        diff_opts = {
          display_mode = "tab",
        },
      }

      local success = pcall(function()
        config.apply(user_config)
      end)

      expect(success).to_be_true()
    end)

    it("should reject invalid display_mode", function()
      local user_config = {
        diff_opts = {
          display_mode = "float",
        },
      }

      local success, err = pcall(function()
        config.apply(user_config)
      end)

      expect(success).to_be_false()
      expect(err:find("display_mode must be 'split' or 'tab'")).not_to_be_nil()
    end)

    it("should reject display_mode with invalid type", function()
      local user_config = {
        diff_opts = {
          display_mode = 123,
        },
      }

      local success, err = pcall(function()
        config.apply(user_config)
      end)

      expect(success).to_be_false()
      expect(err:find("display_mode must be 'split' or 'tab'")).not_to_be_nil()
    end)

    it("should use 'split' as default display_mode", function()
      local user_config = {}

      local final_config = config.apply(user_config)

      expect(final_config.diff_opts.display_mode).to_be("split")
    end)
  end)

  describe("backward compatibility with open_in_new_tab", function()
    it("should map open_in_new_tab=false to display_mode='split'", function()
      local user_config = {
        diff_opts = {
          open_in_new_tab = false,
        },
      }

      local final_config = config.apply(user_config)

      expect(final_config.diff_opts.display_mode).to_be("split")
    end)

    it("should map open_in_new_tab=true to display_mode='tab'", function()
      local user_config = {
        diff_opts = {
          open_in_new_tab = true,
        },
      }

      local final_config = config.apply(user_config)

      expect(final_config.diff_opts.display_mode).to_be("tab")
    end)

    it("should prefer explicit display_mode over open_in_new_tab", function()
      local user_config = {
        diff_opts = {
          display_mode = "split",
          open_in_new_tab = true, -- Should be ignored
        },
      }

      local final_config = config.apply(user_config)

      expect(final_config.diff_opts.display_mode).to_be("split")
    end)

    it("should handle both open_in_current_tab and display_mode correctly", function()
      local user_config = {
        diff_opts = {
          open_in_current_tab = true, -- Maps to open_in_new_tab=false, then to split
        },
      }

      local final_config = config.apply(user_config)

      expect(final_config.diff_opts.display_mode).to_be("split")
    end)
  end)

  describe("layout configuration with display_mode", function()
    it("should accept layout='vertical' with display_mode='split'", function()
      local user_config = {
        diff_opts = {
          display_mode = "split",
          layout = "vertical",
        },
      }

      local success = pcall(function()
        config.apply(user_config)
      end)

      expect(success).to_be_true()
    end)

    it("should accept layout='horizontal' with display_mode='split'", function()
      local user_config = {
        diff_opts = {
          display_mode = "split",
          layout = "horizontal",
        },
      }

      local success = pcall(function()
        config.apply(user_config)
      end)

      expect(success).to_be_true()
    end)

    it("should accept layout with display_mode='tab' (layout is ignored for tab mode)", function()
      local user_config = {
        diff_opts = {
          display_mode = "tab",
          layout = "vertical",
        },
      }

      local success = pcall(function()
        config.apply(user_config)
      end)

      expect(success).to_be_true()
    end)

    it("should use 'vertical' as default layout", function()
      local user_config = {
        diff_opts = {
          display_mode = "split",
        },
      }

      local final_config = config.apply(user_config)

      expect(final_config.diff_opts.layout).to_be("vertical")
    end)
  end)

  describe("integration with other diff_opts", function()
    it("should work with keep_terminal_focus option", function()
      local user_config = {
        diff_opts = {
          display_mode = "tab",
          keep_terminal_focus = true,
        },
      }

      local final_config = config.apply(user_config)

      expect(final_config.diff_opts.display_mode).to_be("tab")
      expect(final_config.diff_opts.keep_terminal_focus).to_be_true()
    end)

    it("should work with hide_terminal_in_new_tab option", function()
      local user_config = {
        diff_opts = {
          display_mode = "tab",
          hide_terminal_in_new_tab = true,
        },
      }

      local final_config = config.apply(user_config)

      expect(final_config.diff_opts.display_mode).to_be("tab")
      expect(final_config.diff_opts.hide_terminal_in_new_tab).to_be_true()
    end)

    it("should work with on_new_file_reject option", function()
      local user_config = {
        diff_opts = {
          display_mode = "split",
          on_new_file_reject = "close_window",
        },
      }

      local final_config = config.apply(user_config)

      expect(final_config.diff_opts.display_mode).to_be("split")
      expect(final_config.diff_opts.on_new_file_reject).to_be("close_window")
    end)
  end)
end)
