require 'term/ansicolor/terminal_modes'

module Term
  module ANSIColor
    # Cursor movement and screen-erasure helpers, built on the shared
    # escape-sequence builder from `Term::ANSIColor::Common`. Each method
    # emits the relevant CSI sequence and optionally appends a payload
    # given as a string argument or a block.
    module Movement
      include Term::ANSIColor::Common

      # Moves the cursor to the given absolute row and column
      # (CUP, `CSI H`).
      #
      # @param line [Integer] the target row, 1-indexed (default: 1)
      # @param column [Integer] the target column, 1-indexed (default: 1)
      # @param string [String, nil] optional text to append to the sequence
      # @yield optional payload appended to the sequence
      # @return [String] the escape sequence followed by any payload
      def move_to(line = 1, column = 1, string = nil, &block)
        move_command("\e[#{line.to_i};#{column.to_i}H", string, &block)
      end

      # Moves the cursor to the given absolute column on the current row
      # (CHA, `CSI G`).
      #
      # @param column [Integer] the target column, 1-indexed (default: 1)
      # @param string [String, nil] optional text to append to the sequence
      # @yield optional payload appended to the sequence
      # @return [String] the escape sequence followed by any payload
      def move_to_column(column = 1, string = nil, &block)
        move_command("\e[#{column.to_i}G", string, &block)
      end

      # Moves the cursor to the given absolute row on the current column
      # (VPA, `CSI f`).
      #
      # @param line [Integer] the target row, 1-indexed (default: 1)
      # @param string [String, nil] optional text to append to the sequence
      # @yield optional payload appended to the sequence
      # @return [String] the escape sequence followed by any payload
      def move_to_line(line = 1, string = nil, &block)
        move_command("\e[#{line.to_i}f", string, &block)
      end

      # Moves the cursor up by the given number of rows
      # (CUU, `CSI A`).
      #
      # @param lines [Integer] the number of rows to move up (default: 1)
      # @param string [String, nil] optional text to append to the sequence
      # @yield optional payload appended to the sequence
      # @return [String] the escape sequence followed by any payload
      def move_up(lines = 1, string = nil, &block)
        move_command("\e[#{lines.to_i}A", string, &block)
      end

      # Moves the cursor down by the given number of rows
      # (CUD, `CSI B`).
      #
      # @param lines [Integer] the number of rows to move down (default: 1)
      # @param string [String, nil] optional text to append to the sequence
      # @yield optional payload appended to the sequence
      # @return [String] the escape sequence followed by any payload
      def move_down(lines = 1, string = nil, &block)
        move_command("\e[#{lines.to_i}B", string, &block)
      end

      # Moves the cursor forward (right) by the given number of columns
      # (CUF, `CSI C`).
      #
      # @param columns [Integer] the number of columns to move right
      #   (default: 1)
      # @param string [String, nil] optional text to append to the sequence
      # @yield optional payload appended to the sequence
      # @return [String] the escape sequence followed by any payload
      def move_forward(columns = 1, string = nil, &block)
        move_command("\e[#{columns.to_i}C", string, &block)
      end

      # Moves the cursor backward (left) by the given number of columns
      # (CUB, `CSI D`).
      #
      # @param columns [Integer] the number of columns to move left
      #   (default: 1)
      # @param string [String, nil] optional text to append to the sequence
      # @yield optional payload appended to the sequence
      # @return [String] the escape sequence followed by any payload
      def move_backward(columns = 1, string = nil, &block)
        move_command("\e[#{columns.to_i}D", string, &block)
      end

      # Moves the cursor to the next line, down by the given number of
      # rows (CNL, `CSI E`).
      #
      # @param lines [Integer] the number of rows to move down (default: 1)
      # @param string [String, nil] optional text to append to the sequence
      # @yield optional payload appended to the sequence
      # @return [String] the escape sequence followed by any payload
      def move_to_next_line(lines = 1, string = nil, &block)
        move_command("\e[#{lines}E", string, &block)
      end

      # Moves the cursor to the previous line, up by the given number of
      # rows (CPL, `CSI F`).
      #
      # @param lines [Integer] the number of rows to move up (default: 1)
      # @param string [String, nil] optional text to append to the sequence
      # @yield optional payload appended to the sequence
      # @return [String] the escape sequence followed by any payload
      def move_to_previous_line(lines = 1, string = nil, &block)
        move_command("\e[#{lines}F", string, &block)
      end

      # Moves the cursor to the top-left corner (row 1, column 1).
      #
      # @param string [String, nil] optional text to append to the sequence
      # @yield optional payload appended to the sequence
      # @return [String] the escape sequence followed by any payload
      # @see #move_to
      def move_home(string = nil, &block)
        move_to(1, 1, string, &block)
      end

      # Clears the entire screen.
      #
      # @param string [String, nil] optional text to append to the sequence
      # @yield optional payload appended to the sequence
      # @return [String] the escape sequence followed by any payload
      # @see #erase_in_display
      def clear_screen(string = nil, &block)
        erase_in_display(2, string, &block)
      end

      # Erases part of the display (ED, `CSI nJ`).
      #
      # @param n [Integer] the erase region: 0 cursor to end, 1 cursor to
      #   start, 2 entire screen, 3 screen plus scrollback (default: 0)
      # @param string [String, nil] optional text to append to the sequence
      # @yield optional payload appended to the sequence
      # @return [String] the escape sequence followed by any payload
      def erase_in_display(n = 0, string = nil, &block)
        move_command("\e[#{n}J", string, &block)
      end

      # Erases part of the current line (EL, `CSI nK`).
      #
      # @param n [Integer] the erase region: 0 cursor to end of line,
      #   1 cursor to start of line, 2 entire line (default: 0)
      # @param string [String, nil] optional text to append to the sequence
      # @yield optional payload appended to the sequence
      # @return [String] the escape sequence followed by any payload
      def erase_in_line(n = 0, string = nil, &block)
        move_command("\e[#{n}K", string, &block)
      end

      # Scrolls the display up by the given number of pages
      # (SU, `CSI S`).
      #
      # @param pages [Integer] the number of pages to scroll up
      #   (default: 1)
      # @param string [String, nil] optional text to append to the sequence
      # @yield optional payload appended to the sequence
      # @return [String] the escape sequence followed by any payload
      def scroll_up(pages = 1, string = nil, &block)
        move_command("\e[#{pages}S", string, &block)
      end

      # Scrolls the display down by the given number of pages
      # (SD, `CSI T`).
      #
      # @param pages [Integer] the number of pages to scroll down
      #   (default: 1)
      # @param string [String, nil] optional text to append to the sequence
      # @yield optional payload appended to the sequence
      # @return [String] the escape sequence followed by any payload
      def scroll_down(pages = 1, string = nil, &block)
        move_command("\e[#{pages}T", string, &block)
      end

      # Saves the current cursor position (DECSC, `CSI s`). Pair with
      # #restore_position or use the convenience wrapper
      # #return_to_position.
      #
      # @param string [String, nil] optional text to append to the sequence
      # @yield optional payload appended to the sequence
      # @return [String] the escape sequence followed by any payload
      # @see #restore_position
      def save_position(string = nil, &block)
        move_command("\e[s", string, &block)
      end

      # Restores the cursor to the last position saved by
      # #save_position (DECRC, `CSI u`).
      #
      # @param string [String, nil] optional text to append to the sequence
      # @yield optional payload appended to the sequence
      # @return [String] the escape sequence followed by any payload
      # @see #save_position
      def restore_position(string = nil, &block)
        move_command("\e[u", string, &block)
      end

      # Emits a save/restore pair that temporarily returns the cursor to
      # the saved position around a payload, without consuming the saved
      # position (DECSC + payload + DECRC).
      #
      # @param string [String, nil] optional text appended to the payload
      # @yield optional payload rendered while the cursor is at the saved
      #   position
      # @return [String] the save, payload, and restore sequences combined
      # @see #save_position
      # @see #restore_position
      def return_to_position(string = nil, &block)
        save_position("") << move_command("", string, &block) << restore_position("")
      end
    end
  end
end
