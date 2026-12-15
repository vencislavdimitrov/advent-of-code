input = File.read(File.basename(__FILE__).gsub('rb', 'input')).split("\n")

squares = 0
(0...input.size).each do |i|
  (0...input[i].size).each do |j|
    next unless input[i][j] == '#'
    (1...[input.size - i, input[i].size - j].min).each do |n|
      squares += 1 if [input[i][j], input[i+n][j], input[i][j+n], input[i+n][j+n]].all? { _1 == '#' }
    end
  end
end
p squares

squares = 0
points = Set.new
(0...input.size).each do |i|
  (0...input[i].size).each do |j|
    points.add([i, j]) if input[i][j] == '#'
  end
end
points.each do |p1|
  points.each do |p2|
    next if p1 == p2

    dx = p2[1] - p1[1]
    dy = p2[0] - p1[0]

    a = [p2[0] - dx, p2[1] + dy]
    b = [p1[0] - dx, p1[1] + dy]

    squares += 1 if points.include?(a) && points.include?(b)
  end
end

p squares / 4
