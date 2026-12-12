require 'tins/terminal'

module Term
  module ANSIColor
    module Common
      def terminal_lines
        Tins::Terminal.lines
      end

      def terminal_columns
        Tins::Terminal.columns
      end

      private

      def move_command(move, string = nil)
        move = move.dup
        if block_given?
          move << yield.to_s
        elsif string.respond_to?(:to_str)
          move << string.to_str
        elsif respond_to?(:to_str)
          move << to_str
        end
        move
      end
    end
  end
end
