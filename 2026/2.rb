input = File.read(File.basename(__FILE__).gsub('rb', 'input')).strip
# input = 'rybryb'

waypoints = 'roygbv'
distance = 0
robot = 0
input.chars.each do |c|
  d = (waypoints[robot..] + waypoints[0...robot]).index(c)
  robot = waypoints.index(c)
  distance += (d > 0 ? d : 6)
end
p distance

distance = 0
robot = 0
chars_tally = input.chars.tally
waypoints.chars.each do |c|
  chars_tally[c] = 0 if chars_tally[c].nil?
end
while chars_tally.values.sum > 0 do
  d = 0
  (1..6).reverse_each do |i|
    if chars_tally[waypoints[(robot + i) % waypoints.size]] > 0
      d = i
      chars_tally[waypoints[(robot + i) % waypoints.size]] -= 1
      break
    end
  end
  robot = (robot + d) % waypoints.size
  distance += (d > 0 ? d : 6)
end

p distance
