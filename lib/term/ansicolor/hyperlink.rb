require 'tins/terminal'

module Term
  module ANSIColor
    # Wraps text in an OSC 8 hyperlink, producing a clickable URL in
    # terminals that support it.
    module Hyperlink
      # Produces an OSC 8 hyperlink wrapping the given payload.
      #
      # @param link [String, nil] the target URL (empty string when nil)
      # @param string [String, nil] the visible text to wrap
      # @option id [String, nil] an optional link identifier
      # @option as_link [Boolean] use the link itself as visible text when
      #   no string is given (default: false)
      # @yield optional payload used as the visible text
      # @return [String] the OSC 8 sequence wrapping the visible text
      # @raise [ArgumentError] if both a string argument and a block are
      #   given and self is not a string
      def hyperlink(link, string = nil, id: nil, as_link: false)
        block_given? && string != nil && !respond_to?(:to_str) and
          raise ArgumentError,
          "Require either the string argument or a block argument"
        if link.nil?
          link = ''
        end
        if as_link && !link.empty?
          string ||= link
        end
        result = ''
        if Term::ANSIColor.coloring?
          result = "\e]8;#{"id=#{id}" unless id.nil?};".dup << link.to_str << "\e\\"
        end
        if block_given?
          result << yield.to_s
        elsif string.respond_to?(:to_str)
          result << string.to_str
        elsif respond_to?(:to_str)
          result << to_str
        else
          return result # only switch on
        end
        result << "\e]8;;\e\\" if Term::ANSIColor.coloring?
        result
      end
    end
  end
end
