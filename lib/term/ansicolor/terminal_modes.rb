require 'term/ansicolor/common'

module Term
  module ANSIColor
    module TerminalModes
      include Term::ANSIColor::Common

      def show_cursor(string = nil, &block)
        move_command("\e[?25h", string, &block)
      end

      def hide_cursor(string = nil, &block)
        move_command("\e[?25l", string, &block)
      end

      def enter_alternate_screen(string = nil, &block)
        move_command("\e[?1049h", string, &block)
      end

      def exit_alternate_screen(string = nil, &block)
        move_command("\e[?1049l", string, &block)
      end

      def start_sync_output(string = nil, &block)
        move_command("\e[?2026h", string, &block)
      end

      def stop_sync_output(string = nil, &block)
        move_command("\e[?2026l", string, &block)
      end
    end
  end
end
