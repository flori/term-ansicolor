require 'test_helper'

class UnderlineTest < Test::Unit::TestCase
  include Term::ANSIColor

  def test_plain_block
    assert_equal "\e[4mfoo\e[0m", underline { 'foo' }
  end

  def test_plain_string
    assert_equal "\e[4mfoo\e[0m", underline('foo')
  end

  def test_default_type
    assert_equal "\e[4:1mfoo\e[0m", underline(type: :default) { 'foo' }
  end

  def test_double_type
    assert_equal "\e[4:2mfoo\e[0m", underline(type: :double) { 'foo' }
  end

  def test_curly_type
    assert_equal "\e[4:3mfoo\e[0m", underline(type: :curly) { 'foo' }
  end

  def test_dotted_type
    assert_equal "\e[4:4mfoo\e[0m", underline(type: :dotted) { 'foo' }
  end

  def test_dashed_type
    assert_equal "\e[4:5mfoo\e[0m", underline(type: :dashed) { 'foo' }
  end

  def test_invalid_type
    assert_raises(ArgumentError) { underline(type: :nix) { 'foo' } }
  end

  def test_hex_color
    assert_equal "\e[4m\e[58;2;255;135;95mfoo\e[0m",
      underline(color: '#ff8040') { 'foo' }
  end

  def test_attribute_color_with_rgb
    assert_equal "\e[4m\e[58;2;128;0;0mfoo\e[0m",
      underline(color: Attribute.get(:red)) { 'foo' }
  end

  def test_attribute_color_without_rgb
    assert_raises(ArgumentError) do
      underline(color: Attribute.get(:bold)) { 'foo' }
    end
  end

  def test_invalid_color_unknown_symbol
    assert_raises(ArgumentError) do
      underline(color: :nix) { 'foo' }
    end
  end

  def test_type_and_color_combined
    assert_equal "\e[4:2m\e[58;2;255;135;95mfoo\e[0m",
      underline(type: :double, color: '#ff8040') { 'foo' }
  end

  def test_underscore_alias
    assert_equal "\e[4mfoo\e[0m", underscore { 'foo' }
  end
end
