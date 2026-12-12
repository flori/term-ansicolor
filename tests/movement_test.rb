require 'test_helper'

class MovementTest < Test::Unit::TestCase
  include Term::ANSIColor

  def test_move_to
    assert_equal "\e[1;1H", move_to
    assert_equal "\e[5;3H", move_to(5, 3)
    assert_equal "\e[5;3Hfoo", move_to(5, 3, "foo")
    assert_equal "\e[5;3Hfoo", move_to(5, 3) { "foo" }
  end

  def test_move_to_column
    assert_equal "\e[1G", move_to_column
    assert_equal "\e[7G", move_to_column(7)
    assert_equal "\e[7Gfoo", move_to_column(7, "foo")
    assert_equal "\e[7Gfoo", move_to_column(7) { "foo" }
  end

  def test_move_to_line
    assert_equal "\e[1f", move_to_line
    assert_equal "\e[9f", move_to_line(9)
    assert_equal "\e[9ffoo", move_to_line(9, "foo")
    assert_equal "\e[9ffoo", move_to_line(9) { "foo" }
  end

  def test_move_up
    assert_equal "\e[1A", move_up
    assert_equal "\e[4A", move_up(4)
    assert_equal "\e[4Afoo", move_up(4, "foo")
    assert_equal "\e[4Afoo", move_up(4) { "foo" }
  end

  def test_move_down
    assert_equal "\e[1B", move_down
    assert_equal "\e[6B", move_down(6)
    assert_equal "\e[6Bfoo", move_down(6, "foo")
    assert_equal "\e[6Bfoo", move_down(6) { "foo" }
  end

  def test_move_forward
    assert_equal "\e[1C", move_forward
    assert_equal "\e[3C", move_forward(3)
    assert_equal "\e[3Cfoo", move_forward(3, "foo")
    assert_equal "\e[3Cfoo", move_forward(3) { "foo" }
  end

  def test_move_backward
    assert_equal "\e[1D", move_backward
    assert_equal "\e[8D", move_backward(8)
    assert_equal "\e[8Dfoo", move_backward(8, "foo")
    assert_equal "\e[8Dfoo", move_backward(8) { "foo" }
  end

  def test_move_to_next_line
    assert_equal "\e[1E", move_to_next_line
    assert_equal "\e[5E", move_to_next_line(5)
    assert_equal "\e[5Efoo", move_to_next_line(5, "foo")
    assert_equal "\e[5Efoo", move_to_next_line(5) { "foo" }
  end

  def test_move_to_previous_line
    assert_equal "\e[1F", move_to_previous_line
    assert_equal "\e[2F", move_to_previous_line(2)
    assert_equal "\e[2Ffoo", move_to_previous_line(2, "foo")
    assert_equal "\e[2Ffoo", move_to_previous_line(2) { "foo" }
  end

  def test_move_home
    assert_equal "\e[1;1H", move_home
    assert_equal "\e[1;1Hfoo", move_home("foo")
    assert_equal "\e[1;1Hfoo", move_home { "foo" }
  end

  def test_clear_screen
    assert_equal "\e[2J", clear_screen
    assert_equal "\e[2Jfoo", clear_screen("foo")
    assert_equal "\e[2Jfoo", clear_screen { "foo" }
  end

  def test_erase_in_display
    assert_equal "\e[0J", erase_in_display
    assert_equal "\e[1J", erase_in_display(1)
    assert_equal "\e[2J", erase_in_display(2)
    assert_equal "\e[3J", erase_in_display(3)
    assert_equal "\e[2Jfoo", erase_in_display(2, "foo")
    assert_equal "\e[2Jfoo", erase_in_display(2) { "foo" }
  end

  def test_erase_in_line
    assert_equal "\e[0K", erase_in_line
    assert_equal "\e[1K", erase_in_line(1)
    assert_equal "\e[2K", erase_in_line(2)
    assert_equal "\e[2Kfoo", erase_in_line(2, "foo")
    assert_equal "\e[2Kfoo", erase_in_line(2) { "foo" }
  end

  def test_scroll_up
    assert_equal "\e[1S", scroll_up
    assert_equal "\e[3S", scroll_up(3)
    assert_equal "\e[3Sfoo", scroll_up(3, "foo")
    assert_equal "\e[3Sfoo", scroll_up(3) { "foo" }
  end

  def test_scroll_down
    assert_equal "\e[1T", scroll_down
    assert_equal "\e[2T", scroll_down(2)
    assert_equal "\e[2Tfoo", scroll_down(2, "foo")
    assert_equal "\e[2Tfoo", scroll_down(2) { "foo" }
  end

  def test_save_position
    assert_equal "\e[s", save_position
    assert_equal "\e[sfoo", save_position("foo")
    assert_equal "\e[sfoo", save_position { "foo" }
  end

  def test_restore_position
    assert_equal "\e[u", restore_position
    assert_equal "\e[ufoo", restore_position("foo")
    assert_equal "\e[ufoo", restore_position { "foo" }
  end

  def test_return_to_position
    assert_equal "\e[s\e[u", return_to_position
    assert_equal "\e[sfoo\e[u", return_to_position("foo")
    assert_equal "\e[sfoo\e[u", return_to_position { "foo" }
  end

  def test_terminal_lines
    assert_equal Tins::Terminal.lines, terminal_lines
  end

  def test_terminal_columns
    assert_equal Tins::Terminal.columns, terminal_columns
  end

  def test_move_command_string_self
    s = (+"payload").extend(Term::ANSIColor)
    assert_equal "\e[5;3Hpayload", s.move_to(5, 3)
    assert_equal "\e[1Gpayload", s.move_to_column(1)
  end
end
