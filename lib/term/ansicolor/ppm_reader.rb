module Term
  module ANSIColor
    # Reads a PPM (P3 or P6) image file and renders it as an ANSI
    # colored string, one half-block character per pixel pair.
    #
    # @example
    #   file = File.open('lambda-red.ppm', 'rb')
    #   ppm = Term::ANSIColor::PPMReader.new(file)
    #   print ppm
    class PPMReader
      include Term::ANSIColor

      # Initializes a new PPM reader.
      #
      # @param io [IO] the PPM file to read
      # @param options [Hash] reader options
      # @option options [Boolean] :true_coloring use 24-bit true colors
      #   instead of the nearest 256-color match
      # @option options [Term::ANSIColor::RGBColorMetrics] :metric the
      #   color-distance metric for nearest-color matching
      # @option options [Boolean] :gray include or exclude gray values
      #   from nearest-color matching
      def initialize(io, options = {})
        @io            = io
        @options       = options
        @buffer        = ''.dup
        if options[:true_coloring]
          @color = -> pixel { on_color Attribute.true_color(pixel, @options) }
        else
          @color = -> pixel { on_color Attribute.nearest_rgb_color(pixel, @options) }
        end
      end

      # Rewinds the underlying IO and re-parses the PPM header.
      # Safe to call on non-seekable streams (pipes), where the rewind
      # silently fails.
      def reset_io
        begin
          @io.rewind
        rescue Errno::ESPIPE
        end
        parse_header
      end

      # Returns an enumerator that yields one row of the image at a time.
      # Each row is an Array of pixel values (3-element Integer arrays).
      #
      # @return [Enumerator] an enumerator of rows
      def rows
        reset_io

        Enumerator.new do |yielder|
          @height.times do
            yielder.yield parse_row
          end
        end
      end

      # Returns all rows of the image as a 2D array.
      #
      # @return [Array<Array<Array<Integer>>>] all pixel rows
      def to_a
        rows.to_a
      end

      # Renders the entire image as an ANSI-colored string using
      # half-block characters. Consecutive pixels with the same
      # color are rendered as bare spaces to reduce escape-sequence
      # overhead.
      #
      # @return [String] the fully rendered ANSI image string
      def to_s
        rows.map do |row|
          last_pixel = nil
          row.map do |pixel|
            if pixel != last_pixel
              last_pixel = pixel
              @color.(pixel) << ' '
            else
              ' '
            end
          end.join << reset << ?\n
        end.join
      end

      private

      # Reads a single row of pixels from the image.
      #
      # @return [Array<Array<Integer>>] a row of RGB pixel values
      def parse_row
        @width.times.map { parse_next_pixel }
      end

      # Reads the next pixel from the buffer, handling both P3 (ASCII)
      # and P6 (binary) formats.
      #
      # @return [Array<Integer>] a 3-element array [r, g, b]
      def parse_next_pixel
        pixel = nil
        case @type
        when 3
          @buffer.empty? and @buffer << next_line
          @buffer.sub!(/(\d+)\s+(\d+)\s+(\d+)\s*/) do
            pixel = [ $1.to_i, $2.to_i, $3.to_i ]
            ''
          end
        when 6
          @buffer.size < 3 and @buffer << @io.read(8192)
          pixel = @buffer.slice!(0, 3).unpack('C3')
        end
        pixel
      end

      # Parses the PPM file header to extract the format type
      # (3 or 6), dimensions, and validates the max color value (255).
      #
      # @raise [RuntimeError] if the format is unknown, dimensions are
      #   missing, or max color is not 255
      def parse_header
        (line = next_line) =~ /^P([36])$/ or raise "unknown type #{line.to_s.chomp.inspect}"
        @type = $1.to_i

        if next_line =~ /^(\d+)\s+(\d+)$/
          @width, @height = $1.to_i, $2.to_i
        else
          raise "missing dimensions"
        end

        unless next_line =~ /^255$/
          raise "only 255 max color images allowed"
        end
      end

      # Reads the next non-comment, non-blank line from the IO.
      #
      # @return [String, nil] the next content line, or nil at EOF
      def next_line
        while line = @io.gets and line =~ /^#|^\s$/
        end
        line
      end
    end
  end
end
