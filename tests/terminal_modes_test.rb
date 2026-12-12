require 'test_helper'

class TerminalModesTest < Test::Unit::TestCase
  include Term::ANSIColor

  def test_show_cursor
    assert_equal "\e[?25h", show_cursor
    assert_equal "\e[?25hfoo", show_cursor('foo')
    assert_equal "\e[?25hfoo", show_cursor { 'foo' }
  end

  def test_hide_cursor
    assert_equal "\e[?25l", hide_cursor
    assert_equal "\e[?25lfoo", hide_cursor('foo')
    assert_equal "\e[?25lfoo", hide_cursor { 'foo' }
  end

  def test_enter_alternate_screen
    assert_equal "\e[?1049h", enter_alternate_screen
    assert_equal "\e[?1049hfoo", enter_alternate_screen('foo')
    assert_equal "\e[?1049hfoo", enter_alternate_screen { 'foo' }
  end

  def test_exit_alternate_screen
    assert_equal "\e[?1049l", exit_alternate_screen
    assert_equal "\e[?1049lfoo", exit_alternate_screen('foo')
    assert_equal "\e[?1049lfoo", exit_alternate_screen { 'foo' }
  end

  def test_start_sync_output
    assert_equal "\e[?2026h", start_sync_output
    assert_equal "\e[?2026hfoo", start_sync_output('foo')
    assert_equal "\e[?2026hfoo", start_sync_output { 'foo' }
  end

  def test_stop_sync_output
    assert_equal "\e[?2026l", stop_sync_output
    assert_equal "\e[?2026lfoo", stop_sync_output('foo')
    assert_equal "\e[?2026lfoo", stop_sync_output { 'foo' }
  end
end
