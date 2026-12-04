# frozen_string_literal: true

module Atg
  # One tank's in-tank leak test setup from function 611: duration, leak rate,
  # method, and the method's schedule. The schedule's length depends on the
  # method, so the report reads SCHEDULE_LENGTHS to find where each block ends.
  class TankLeakTestMethod < Base
    METHODS = {
      "1" => :on_date,
      "2" => :annually,
      "3" => :monthly,
      "4" => :weekly,
      "5" => :daily,
      "6" => :automatic,
      "7" => :csld
    }.freeze

    SCHEDULE_LENGTHS = {
      "1" => 10, # YYMMDDHHmm
      "2" => 8, # MMWDHHmm
      "3" => 6, # WDHHmm
      "4" => 5, # DHHmm
      "5" => 4, # HHmm
      "6" => 0,
      "7" => 0
    }.freeze

    LEAK_RATES = {"0" => 0.2, "1" => 0.1}.freeze

    DISABLED_START_TIME = "EE00"

    # The 6-character block header (TTDDRM) comes before the schedule.
    HEADER_LENGTH = 6

    attr_accessor :number, :duration, :leak_rate, :test_method, :schedule,
      :test_date, :month, :week, :weekday, :start_time

    def initialize(data)
      @number = data[0..1]
      @duration = data[2..3].to_i
      @leak_rate = LEAK_RATES.fetch(data[4])
      @test_method = METHODS.fetch(data[5])
      @schedule = data[HEADER_LENGTH..].to_s

      parse_schedule
    end

    # A scheduled test whose start time reads EE00 never runs.
    def start_time_disabled?
      @start_time_code == DISABLED_START_TIME
    end

    private

    def parse_schedule
      case test_method
      when :on_date
        @test_date = Date.new(2000 + schedule[0..1].to_i, schedule[2..3].to_i, schedule[4..5].to_i)
        parse_start_time(schedule[6..9])
      when :annually
        @month = schedule[0..1].to_i
        @week = schedule[2].to_i
        @weekday = schedule[3].to_i
        parse_start_time(schedule[4..7])
      when :monthly
        @week = schedule[0].to_i
        @weekday = schedule[1].to_i
        parse_start_time(schedule[2..5])
      when :weekly
        @weekday = schedule[0].to_i
        parse_start_time(schedule[1..4])
      when :daily
        parse_start_time(schedule[0..3])
      end
    end

    # HHmm becomes "HH:mm"; EE00 (disabled) leaves start_time nil.
    def parse_start_time(code)
      @start_time_code = code
      @start_time = "#{code[0..1]}:#{code[2..3]}" unless code == DISABLED_START_TIME
    end
  end
end
