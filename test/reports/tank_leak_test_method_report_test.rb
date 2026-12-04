# frozen_string_literal: true

require "test_helper"

class TankLeakTestMethodReportTest < Minitest::Test
  # Answers every command with one canned frame, for replies other than the fixture.
  class FrameAdapter
    def initialize(frame) = @frame = frame

    def write(_command_string) = @frame
  end

  def run_frame(body)
    frame = "#{Atg::SOH}#{body}&&"
    frame += format("%04X", -frame.bytes.sum & 0xFFFF)
    Atg::TankLeakTestMethodReport.new(adapter: FrameAdapter.new(frame)).run
  end

  def test_weekly_tests_from_fixture
    entries = report_response(Atg::TankLeakTestMethodReport)

    assert_equal 2, entries.size

    assert_equal "01", entries[0].number
    assert_equal 2, entries[0].duration
    assert_in_delta 0.2, entries[0].leak_rate
    assert_equal :weekly, entries[0].test_method
    assert_equal 3, entries[0].weekday
    assert_equal "00:00", entries[0].start_time
    refute entries[0].start_time_disabled?

    assert_equal "02", entries[1].number
    assert_equal :weekly, entries[1].test_method
  end

  def test_csld_blocks_have_no_schedule
    entries = run_frame("i611002612031048010207030207")

    assert_equal %w[01 03], entries.map(&:number)
    assert_equal [:csld, :csld], entries.map(&:test_method)
    assert_equal "", entries[0].schedule
    assert_nil entries[0].start_time
  end

  def test_no_tank_with_a_test_set_up
    assert_empty run_frame("i611002612031149")
  end

  def test_every_schedule_format
    entries = run_frame([
      "i611002612031048",
      "010211", "2606152200", # on date, Jun 15 2026 at 22:00
      "022412", "0617EE00", # annually, June, week 1, Sunday, disabled
      "030413", "221430", # monthly, week 2, Tuesday, 14:30
      "040205", "2100", # daily, 21:00
      "050206" # automatic
    ].join)

    assert_equal [:on_date, :annually, :monthly, :daily, :automatic], entries.map(&:test_method)

    on_date = entries[0]
    assert_in_delta 0.1, on_date.leak_rate
    assert_equal Date.new(2026, 6, 15), on_date.test_date
    assert_equal "22:00", on_date.start_time

    annually = entries[1]
    assert_equal 24, annually.duration
    assert_equal [6, 1, 7], [annually.month, annually.week, annually.weekday]
    assert annually.start_time_disabled?
    assert_nil annually.start_time

    monthly = entries[2]
    assert_equal [2, 2], [monthly.week, monthly.weekday]
    assert_equal "14:30", monthly.start_time

    assert_equal "21:00", entries[3].start_time
    assert_equal "", entries[4].schedule
  end

  def test_unknown_method_raises
    assert_raises(Atg::InvalidResponseError) { run_frame("i611002612031048010208") }
  end
end
