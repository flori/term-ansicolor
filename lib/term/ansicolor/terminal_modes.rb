require 'term/ansicolor/common'

module Term
  module ANSIColor
    # Toggleable terminal private modes (DECSET/DECRST, `CSI ? Ps h/l`).
    # Provides cursor-visibility, alternate-screen-buffer, and
    # synchronized-output helpers.
    module TerminalModes
      include Term::ANSIColor::Common

      # Makes the cursor visible (DEC private mode 25, DECTCEM).
      #
      # @overload show_cursor
      #   @yield the payload appended after the escape sequence
      #   @return [String] the escape sequence with any yielded payload
      #
      # @overload show_cursor(string)
      #   @param string [String] the text to append to the sequence
      #   @return [String] the escape sequence followed by the text
      def show_cursor(string = nil, &block)
        move_command("\e[?25h", string, &block)
      end

      # Hides the cursor (DEC private mode 25, DECTCEM).
      #
      # @overload hide_cursor
      #   @yield the payload appended after the escape sequence
      #   @return [String] the escape sequence with any yielded payload
      #
      # @overload hide_cursor(string)
      #   @param string [String] the text to append to the sequence
      #   @return [String] the escape sequence followed by the text
      def hide_cursor(string = nil, &block)
        move_command("\e[?25l", string, &block)
      end

      # Switches to the alternate screen buffer, saving the cursor
      # position (DEC private mode 1049). The primary buffer contents
      # are preserved and restored on exit.
      #
      # @overload enter_alternate_screen
      #   @yield the payload appended after the escape sequence
      #   @return [String] the escape sequence with any yielded payload
      #
      # @overload enter_alternate_screen(string)
      #   @param string [String] the text to append to the sequence
      #   @return [String] the escape sequence followed by the text
      def enter_alternate_screen(string = nil, &block)
        move_command("\e[?1049h", string, &block)
      end

      # Restores the primary screen buffer from the alternate, restoring
      # the saved cursor position (DEC private mode 1049).
      #
      # @overload exit_alternate_screen
      #   @yield the payload appended after the escape sequence
      #   @return [String] the escape sequence with any yielded payload
      #
      # @overload exit_alternate_screen(string)
      #   @param string [String] the text to append to the sequence
      #   @return [String] the escape sequence followed by the text
      def exit_alternate_screen(string = nil, &block)
        move_command("\e[?1049l", string, &block)
      end

      # Starts a synchronized output region (DEC private mode 2026).
      # The terminal buffers all output until the matching
      # #stop_sync_output, then renders it atomically to prevent
      # tearing or flicker.
      #
      # @overload start_sync_output
      #   @yield the payload appended after the escape sequence
      #   @return [String] the escape sequence with any yielded payload
      #
      # @overload start_sync_output(string)
      #   @param string [String] the text to append to the sequence
      #   @return [String] the escape sequence followed by the text
      def start_sync_output(string = nil, &block)
        move_command("\e[?2026h", string, &block)
      end

      # Ends a synchronized output region started by #start_sync_output
      # (DEC private mode 2026). The terminal flushes its buffer and
      # renders the accumulated output atomically.
      #
      # @overload stop_sync_output
      #   @yield the payload appended after the escape sequence
      #   @return [String] the escape sequence with any yielded payload
      #
      # @overload stop_sync_output(string)
      #   @param string [String] the text to append to the sequence
      #   @return [String] the escape sequence followed by the text
      def stop_sync_output(string = nil, &block)
        move_command("\e[?2026l", string, &block)
      end
    end
  end
end
