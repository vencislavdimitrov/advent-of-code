input = File.read(File.basename(__FILE__).gsub('rb', 'input')).split("\n")
input = input.map { i = _1.index(' '); [_1[...i], _1[i+1..]] }

def calc(input, str)
  case str
  when /is at (\d+),(\d+)/
    [$1.to_i, $2.to_i]
  when /is ([+-]\d+),([+-]\d+) from (.+)/
    a = calc(input, input.find { _1[0] == $3 }[1])
    [a[0] + $1.to_i, a[1] + $2.to_i]
  when /is between (.+) and (.+)/
    a = calc(input, input.find { _1[0] == $1 }[1])
    b = calc(input, input.find { _1[0] == $2 }[1])
    [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2]
  end
end

puts calc(input, input.find { _1[0] == 'SHOVEL' }[1]).join(',')

require "z3"
solver = Z3::Solver.new
world = Hash.new do |h, name|
  h[name] = [Z3.Real("#{name}_x"), Z3.Real("#{name}_y")]
end

input.group_by{ _1[0] }.each do |name, is|
  is.each do |i|
    case i[1]
    when /is at (\d+),(\d+)/
      x, y = world[name]
      solver.assert(x == $1.to_i)
      solver.assert(y == $2.to_i)
    when /is ([+-]\d+),([+-]\d+) from (.+)/
      x, y = world[name]
      x_from, y_from = world[$3]
      solver.assert(x == x_from + $1.to_i)
      solver.assert(y == y_from + $2.to_i)
    when /is between (.+) and (.+)/
      x, y = world[name]
      x1, y1 = world[$1]
      x2, y2 = world[$2]
      solver.assert(x == (x1 + x2) / 2)
      solver.assert(y == (y1 + y2) / 2)
    end
  end
end
if solver.check == :sat
  model = solver.model
  target_x, target_y = world["X"]

  x = model[target_x]
  y = model[target_y]
  puts [x, y].join(",")
else
  fail "No solution found"
end
