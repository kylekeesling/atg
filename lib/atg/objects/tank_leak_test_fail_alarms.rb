# frozen_string_literal: true

module Atg
  # One tank's leak test fail alarm switches from function 62D. Each is true
  # when the console raises an alarm for that kind of failed test.
  class TankLeakTestFailAlarms < Base
    attr_accessor :number, :gross, :periodic, :annual

    def initialize(data)
      @number = data[0..1]
      @gross = data[2] == "1"
      @periodic = data[3] == "1"
      @annual = data[4] == "1"
    end
  end
end
