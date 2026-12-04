# frozen_string_literal: true

module Atg
  class TankLeakTestFailAlarmsReport < Report
    def command_code
      "i62D00"
    end

    def result_object
      TankLeakTestFailAlarms
    end

    def result_length
      5
    end
  end
end
