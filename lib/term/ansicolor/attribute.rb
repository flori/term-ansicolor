module Term
  module ANSIColor
    # Represents a single ANSI SGR (Select Graphic Rendition) attribute:
    # a named code that can be applied to text as a foreground color,
    # background color, or text style (bold, italic, underline, etc.).
    # Instances are registered via the .set class method and looked up
    # by name through the [] or .get class methods.
    class Attribute
      @__store__ = {}

      # Registers a new SGR attribute in the global store.
      #
      # @param name [Symbol] the attribute name (e.g. :red, :bold)
      # @param code [Integer, String] the raw SGR parameter
      # @param options [Hash] attribute configuration
      # @option options [String] :html hex color for RGB lookup
      # @option options [String] :direct hex color for direct 16-color
      # @option options [Integer] :red, :green, :blue explicit RGB channels
      # @option options [Boolean] :background marks a background color
      # @option options [Boolean] :skip_definition do not generate a
      #   convenience method on Term::ANSIColor
      # @return [Attribute] the newly created attribute instance
      def self.set(name, code, **options)
        name = name.to_sym
        result = @__store__[name] = new(name, code, options)
        unless options[:skip_definition]
          ::Term::ANSIColor.class_eval do
            define_method(name) do |string = nil, &block|
              apply_attribute(name, string, &block)
            end
          end
        end
        result
      end

      # Yields every registered attribute to the block.
      #
      # @yield [Attribute] each registered attribute
      def self.attributes(&block)
        @__store__.each_value(&block)
      end

      # Resolves a name, color value, or attribute instance to a concrete
      # Attribute object. In true-color mode, numeric and hex values produce
      # 24-bit true-color attributes; otherwise the nearest 256-color match
      # is returned.
      #
      # @param name [Symbol, Integer, String, Array, Attribute] the value
      #   to resolve
      # @param true_coloring [Boolean, nil] override the global true-color
      #   setting; nil defers to Term::ANSIColor.true_coloring?
      # @return [Attribute] the resolved attribute
      def self.[](name, true_coloring: false)
        true_coloring ||= Term::ANSIColor.true_coloring?
        if true_coloring
          case
          when self === name                              then name
          when Array === name                             then true_color name
          when name.respond_to?(:to_rgb_triple)           then true_color(name.to_rgb_triple.to_a)
          when name.to_s =~ /\A(on_)?(\d+)\z/             then get "#$1color#$2"
          when name.to_s =~ /\A#([0-9a-f]{3}){1,2}\z/i    then true_color name
          when name.to_s =~ /\Aon_#([0-9a-f]{3}){1,2}\z/i then on_true_color name
          else                                            get name
          end
        else
          case
          when self === name                              then name
          when Array === name                             then nearest_rgb_color name
          when name.respond_to?(:to_rgb_triple)           then nearest_rgb_color(name.to_rgb_triple.to_a)
          when name.to_s =~ /\A(on_)?(\d+)\z/             then get "#$1color#$2"
          when name.to_s =~ /\A#([0-9a-f]{3}){1,2}\z/i    then nearest_rgb_color name
          when name.to_s =~ /\Aon_#([0-9a-f]{3}){1,2}\z/i then nearest_rgb_on_color name
          else                                            get name
          end
        end
      end

      # Looks up a registered attribute by name.
      #
      # @param name [Symbol, String] the attribute name
      # @return [Attribute, nil] the attribute, or nil if not found
      def self.get(name)
        @__store__[name.to_sym]
      end

      class << self
        # Yields every registered RGB-capable attribute (those with a
        # non-nil #to_rgb_triple) to the block.
        #
        # @param options [Hash] filter options
        # @option options [Boolean] :gray include (true) or exclude
        #   (false) gray values
        # @yield [Attribute] each RGB-capable attribute
        def rgb_colors(options = {}, &block)
          colors = attributes.select(&:rgb_color?)
          if options.key?(:gray) && !options[:gray]
            colors = colors.reject(&:gray?)
          end
          colors.each(&block)
        end

        # Yields every registered foreground RGB color attribute.
        #
        # @param options [Hash] filter options (see #rgb_colors)
        # @yield [Attribute] each foreground RGB color attribute
        def rgb_foreground_colors(options = {}, &block)
          rgb_colors(options).reject(&:background?).each(&block)
        end

        # Yields every registered background RGB color attribute.
        #
        # @param options [Hash] filter options (see #rgb_colors)
        # @yield [Attribute] each background RGB color attribute
        def rgb_background_colors(options = {}, &block)
          rgb_colors(options).select(&:background?).each(&block)
        end
      end

      # Yields every registered non-RGB (text-style) attribute such as
      # :bold, :italic, :underline.
      #
      # @yield [Attribute] each named (non-color) attribute
      def self.named_attributes(&block)
        @named_attributes ||= attributes.reject(&:rgb_color?).each(&block)
      end

      # Finds the registered foreground RGB color closest to the given
      # color value using the configured distance metric.
      #
      # @param color [RGBTriple, Array, String] the target color
      # @param options [Hash] metric and filter options
      # @return [Attribute] the nearest foreground color attribute
      def self.nearest_rgb_color(color, options = {})
        rgb = RGBTriple[color]
        rgb_foreground_colors(options).min_by { |c| c.distance_to(rgb, options) }
      end

      # Finds the registered background RGB color closest to the given
      # color value using the configured distance metric.
      #
      # @param color [RGBTriple, Array, String] the target color
      # @param options [Hash] metric and filter options
      # @return [Attribute] the nearest background color attribute
      def self.nearest_rgb_on_color(color, options = {})
        rgb = RGBTriple[color]
        rgb_background_colors(options).min_by { |c| c.distance_to(rgb, options) }
      end

      # Creates a 24-bit true-color foreground attribute for the given
      # color value.
      #
      # @param color [RGBTriple, Array, String] the target color
      # @param options [Hash] unused, reserved for future use
      # @return [Attribute] a true-color foreground attribute
      def self.true_color(color, options = {})
        rgb = RGBTriple[color]
        new(:true, "", { true_color: rgb, background: false })
      end

      # Creates a 24-bit true-color background attribute for the given
      # color value.
      #
      # @param color [RGBTriple, Array, String] the target color
      # @param options [Hash] unused, reserved for future use
      # @return [Attribute] a true-color background attribute
      def self.on_true_color(color, options = {})
        rgb = RGBTriple[color]
        new(:on_true, "", { true_color: rgb, background: true })
      end

      # Initializes a new Attribute instance.
      #
      # @param name [Symbol] the attribute name
      # @param code [Integer, String] the raw SGR parameter
      # @param options [Hash] configuration (see .set for accepted keys)
      def initialize(name, code, options = {})
        @name       = name.to_sym
        @background = !!options[:background]
        @code       = code.to_s
        @direct     = false
        @true_color = false
        if rgb = options[:true_color]
          @true_color = true
          @rgb = rgb
        elsif rgb = options[:direct]
          @direct = true
          @rgb = RGBTriple.from_html(rgb)
        elsif html = options[:html]
          @rgb = RGBTriple.from_html(html)
        elsif options.slice(:red, :green, :blue).size == 3
          @rgb = RGBTriple.from_hash(options)
        else
          @rgb = nil # prevent instance variable not initialized warnings
        end
      end

      # @!attribute [r] name
      #   @return [Symbol] the attribute name
      attr_reader :name

      # Returns the SGR parameter code for this attribute, formatted
      # according to its color type (true-color, 256-color, direct 16,
      # or plain SGR).
      #
      # @return [String] the SGR parameter string
      def code
        if true_color?
          background? ? "48;2;#{@rgb.to_a * ?;}" : "38;2;#{@rgb.to_a * ?;}"
        elsif rgb_color?
          background? ? "48;5;#{@code}" : "38;5;#{@code}"
        elsif direct?
          background? ? (@code.to_i + 10).to_s : @code
        else
          @code
        end
      end

      # Applies this attribute to a string or block result, wrapping it
      # in the appropriate ANSI escape sequence.
      #
      # @param string [String, nil] the text to color
      # @yield optional block whose return value is colored
      # @return [String] the colored string with Term::ANSIColor extended
      def apply(string = nil, &block)
        ::Term::ANSIColor.apply_attribute(self, string, &block)
      end

      # @return [Boolean] true if this is a background color attribute
      def background?
        !!@background
      end

      # @return [Boolean] true if this uses a direct 16-color SGR code
      def direct?
        !!@direct
      end

      # @!attribute [w] background
      #   Overrides the background flag on a copy of this attribute.
      #   Accepts a Boolean value.
      attr_writer :background

      # @!attribute [r] rgb
      #   @return [RGBTriple, nil] the RGB triple backing this attribute,
      #     or nil for plain SGR text-style attributes
      attr_reader :rgb

      # @return [Boolean] true if this is a 256-color RGB attribute
      #   (not true-color, not direct)
      def rgb_color?
        !!@rgb && !@true_color && !@direct
      end

      # @return [Boolean] true if this is a 24-bit true-color attribute
      def true_color?
        !!(@rgb && @true_color)
      end

      # @return [Boolean] true if this is a gray 256-color attribute
      def gray?
        rgb_color? && to_rgb_triple.gray?
      end

      # @return [RGBTriple, nil] the RGB triple backing this attribute
      def to_rgb_triple
        @rgb
      end

      # Computes the perceptual color distance between this attribute's
      # RGB value and another color-bearing object. Returns Float::INFINITY
      # if either side lacks an RGB triple.
      #
      # @param other [Object] any object responding to #to_rgb_triple
      # @param options [Hash] metric and filter options
      # @return [Float] the color distance
      def distance_to(other, options = {})
        if our_rgb = to_rgb_triple and
          other.respond_to?(:to_rgb_triple) and
          other_rgb = other.to_rgb_triple
        then
          our_rgb.distance_to(other_rgb, options)
        else
          1 / 0.0
        end
      end

      # Produces a gradient of Attribute objects interpolating between
      # this attribute's color and another's. The number of intermediate
      # steps is controlled by the :steps option. If the other side lacks
      # an RGB triple, an empty array is returned.
      #
      # @param other [Object] any object responding to #to_rgb_triple
      # @param options [Hash] gradient options
      # @option options [Integer] :steps number of intermediate steps
      #   (default: 16)
      # @option options [Boolean] :true_coloring use true-color or
      #   nearest-256-color for intermediate values
      # @return [Array<Attribute>] the gradient
      def gradient_to(other, options = {})
        if our_rgb = to_rgb_triple and
            other.respond_to?(:to_rgb_triple) and
            other_rgb = other.to_rgb_triple
          then
          true_coloring = options[:true_coloring] || Term::ANSIColor.true_coloring?
          our_rgb.gradient_to(other_rgb, options).map do |rgb_triple|
            if true_coloring
              self.class.true_color(rgb_triple, options)
            else
              self.class.nearest_rgb_color(rgb_triple, options)
            end
          end
        else
          []
        end
      end
    end
  end
end
