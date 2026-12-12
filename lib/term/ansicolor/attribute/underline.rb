module Term
  module ANSIColor
    class Attribute
      # Provides underline styling via the SGR underline parameter
      # (SGR 4 / extended SGR 4:n).
      #
      # The `underline` attribute is registered with `skip_definition: true`
      # so the generic single-argument accessor is not auto-generated;
      # instead the full method below handles line type and optional color.
      module Underline
        Attribute.set :underline,  4, skip_definition: true
        Attribute.set :underscore, 4, skip_definition: true # synonym for :underline

        # Underlines +string+ or the block's return value, optionally with
        # a specific line type and color.
        #
        # @overload underline
        #   @yield the payload to underline
        #   @return [String] the underlined payload
        #
        # @overload underline(string)
        #   @param string [String] the text to underline
        #   @return [String] the underlined text
        #
        # @param string [String, nil] optional text to underline
        # @option color [Object] a color name, hex string, or
        #   `Attribute`/`RGBTriple` for the underline color
        # @option type [Symbol] the line style: `nil` (plain, SGR 4),
        #   `:default` (4:1), `:double` (4:2), `:curly` (4:3),
        #   `:dotted` (4:4), or `:dashed` (4:5)
        # @yield optional payload to underline (used when +string+ is nil)
        # @return [String] the underlined string or payload
        # @raise [ArgumentError] if +type+ is not a recognized line style
        def underline(string = nil, color: nil, type: nil, &block)
          code = {
            nil =>   4,
            default: '4:1',
            double:  '4:2',
            curly:   '4:3',
            dotted:  '4:4',
            dashed:  '4:5',
          }.fetch(type) { raise ArgumentError, "invalid line type" }
          if color
            a = Term::ANSIColor::Attribute[color]
            color_code =
              if rgb = a.ask_and_send(:to_rgb_triple).full?(:to_a)
                "\e[58;2;#{rgb * ?;}"
              elsif color_name = a.ask_and_send(:name).full?(:inspect)
                raise ArgumentError, "invalid color #{color_name}"
              else
                raise ArgumentError, "invalid color #{a.inspect}"
              end
            code = "#{code}m#{color_code}"
          end
          apply_code(code, string, &block)
        end

        # Alias for #underline.
        alias underscore underline
      end
    end
  end
end
