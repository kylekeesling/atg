# frozen_string_literal: true

module Atg
  # Function 611: each tank's in-tank leak test method and schedule. Only
  # tanks with a test set up get a block, so an empty answer means none do.
  class TankLeakTestMethodReport < Report
    def command_code
      "i61100"
    end

    def result_object
      TankLeakTestMethod
    end

    # Blocks vary in length with the method (M), so walk them one at a time.
    def parse_response_results
      results = []
      cursor = 0

      while cursor < @results_data.length
        method_code = @results_data[cursor + TankLeakTestMethod::HEADER_LENGTH - 1]
        schedule_length = TankLeakTestMethod::SCHEDULE_LENGTHS.fetch(method_code) do
          raise InvalidResponseError.new("unknown leak test method '#{method_code}' in '#{command_code}' response")
        end

        block_length = TankLeakTestMethod::HEADER_LENGTH + schedule_length
        results << result_object.new(@results_data[cursor, block_length])
        cursor += block_length
      end

      results
    end
  end
end
