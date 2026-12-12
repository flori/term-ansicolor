require 'tins/terminal'

module Term
  module ANSIColor
    # Shared plumbing used by the higher-level `Movement` and
    # `TerminalModes` modules: terminal size queries plus the escape
    # sequence builder. Not meant to be mixed in directly.
    module Common
      # Returns the number of lines (rows) in the current terminal.
      #
      # @return [Integer] the terminal height in rows
      def terminal_lines
        Tins::Terminal.lines
      end

      # Returns the number of columns (width) in the current terminal.
      #
      # @return [Integer] the terminal width in columns
      def terminal_columns
        Tins::Terminal.columns
      end

      private

      # Builds a full escape-sequence string by appending a payload to a
      # movement command.
      #
      # @overload move_command(move)
      #   Uses +self+ (when it is a string) as the payload.
      #   @param move [String] the raw escape sequence
      #
      # @overload move_command(move, string)
      #   Uses the given string as the payload.
      #   @param move [String] the raw escape sequence
      #   @param string [String] the text to append to the sequence
      #
      # @overload move_command(move, &block)
      #   Uses the block's return value as the payload.
      #   @param move [String] the raw escape sequence
      #   @yield the payload builder
      #
      # @return [String] the escape sequence followed by the payload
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
