# quiz.rb - Stage quiz in the terminal (plain Ruby version of the Rails quiz site)
# Run with: ruby quiz.rb
#
# Stages 1 to 5. Type the next stage number to move forward.
# Anything else is refused and the stage stays the same.
# A negative number resets to 0. Press Ctrl-D (Ctrl-Z then Enter on Windows) to quit.

LAST_STAGE = 5

def next_state(state, text)
  number = Integer(text, exception: false)
  return state if number.nil? 

  if number < 0
    0 \
  elsif number == state + 1 && number <= LAST_STAGE
    number                     
  else
    state                             
  end
end


def boxes(state)
  start = (state - 1).clamp(1, 3)
  (start..start + 2).map { |n| n == state ? "[#{n}]" : " #{n} " }.join(" ")
end

def run
  state = 1
  loop do
    puts "\nStage: #{state}   #{boxes(state)}"
    print "Next number> "
    input = gets
    if input.nil?
      puts "\nExiting quiz."
      break
    end
    state = next_state(state, input.strip)
  end
end

run if __FILE__ == $PROGRAM_NAME
