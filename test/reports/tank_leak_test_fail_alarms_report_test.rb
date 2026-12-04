# frozen_string_literal: true

require "test_helper"

class TankLeakTestFailAlarmsReportTest < Minitest::Test
  def test_tank_leak_test_fail_alarms_report
    entries = report_response(Atg::TankLeakTestFailAlarmsReport)

    assert_equal 3, entries.size

    assert_equal "01", entries[0].number
    assert_equal [true, true, true], [entries[0].gross, entries[0].periodic, entries[0].annual]

    assert_equal "02", entries[1].number
    assert_equal [true, true, true], [entries[1].gross, entries[1].periodic, entries[1].annual]

    assert_equal "03", entries[2].number
    assert_equal [false, false, false], [entries[2].gross, entries[2].periodic, entries[2].annual]
  end
end
