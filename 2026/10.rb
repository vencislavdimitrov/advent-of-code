require 'algorithms'
input = File.read(File.basename(__FILE__).gsub('rb', 'input')).split("\n\n")

regions = input.map { _1.split("\n") }

DIRS = [[0, 1], [1, 0], [0, -1], [-1, 0]]

def open?(grid, cell)
  ['.', 'S', '@'].include?(grid[cell[0]][cell[1]])
end

def distances_to(grid, finish)
  dist = { finish => 0 }
  queue = [finish]
  until queue.empty?
    cell = queue.shift
    DIRS.each do |dr, dc|
      n = [cell[0] + dr, cell[1] + dc]
      next if dist[n] || !open?(grid, n)

      dist[n] = dist[cell] + 1
      queue << n
    end
  end
  dist
end

def predecessors(grid, cell, d)
  back = [cell[0] - d[0], cell[1] - d[1]]
  preds = []
  preds << back if open?(grid, back)
  preds << cell unless open?(grid, [cell[0] + d[0], cell[1] + d[1]])
  preds
end

def pair_distances(grid_a, grid_b, finish_a, finish_b)
  dist = { [finish_a, finish_b] => 0 }
  queue = [[finish_a, finish_b]]
  until queue.empty?
    a, b = queue.shift
    DIRS.each do |d|
      predecessors(grid_a, a, d).product(predecessors(grid_b, b, d)).each do |prev|
        next if dist[prev]

        dist[prev] = dist[[a, b]] + 1
        queue << prev
      end
    end
  end
  dist
end

def h(robots, to_finish, pairs)
  single = robots.each_with_index.map { |cell, i| to_finish[i][cell] }.max
  pair = pairs.map { |i, j, d| d[[robots[i], robots[j]]] || Float::INFINITY }.max || 0
  [single, pair].max
end

def dijkstra(input, start, finish)
  to_finish = input.each_with_index.map { |grid, i| distances_to(grid, finish[i]) }
  pairs = input.size < 3 ? [] : (0...input.size).to_a.combination(2).map do |i, j|
    [i, j, pair_distances(input[i], input[j], finish[i], finish[j])]
  end

  dist = Hash.new { Float::INFINITY }
  visited = {}
  unvisited = Containers::MinHeap.new
  unvisited << [h(start, to_finish, pairs), 0, start]
  dist[start] = 0

  until unvisited.empty?
    _, cost, current = unvisited.pop

    return cost if current == finish
    next if visited[current]

    visited[current] = true

    [[0, 1], [1, 0], [0, -1], [-1, 0]].each do |new_dir|
      step = current.each_with_index.map do |current_step, i|
        new_step = [current_step[0] + new_dir[0], current_step[1] + new_dir[1]]
        ['.', 'S', '@'].include?(input[i][new_step[0]][new_step[1]]) ? new_step : current_step
      end
      next if step == current

      if 1 + cost < dist[step]
        dist[step] = 1 + cost
        unvisited << [dist[step] + h(step, to_finish, pairs), dist[step], step]
      end
    end
  end
  Float::INFINITY
end

(0...regions.size).each do |i|
  region = regions[i]
  splits = (0...region[0].size).to_a.filter { |c| region.map { _1[c]}.all? {_1 == '#'} }

  splitted_regions = []
  splits.each_cons(2) do |s|
    splitted_regions << region.map { _1[s[0]..s[1]] }
  end

  regions[i] = splitted_regions
end

instructions = []
regions.each do |region|
  region_sum = 0
  region.each do |split_region|
    start = [split_region.index { _1.include?('@') }, split_region[split_region.index { _1.include?('@') }].index('@')]
    finish = [split_region.index { _1.include?('S') }, split_region[split_region.index { _1.include?('S') }].index('S')]
    region_sum += dijkstra([split_region], [start], [finish])
  end
  instructions << region_sum
end
p instructions.reduce(1, :*)


instructions = []
regions.each do |region|
  starts = []
  finishes = []
  region.each do |split_region|
    starts << [split_region.index { _1.include?('@') }, split_region[split_region.index { _1.include?('@') }].index('@')]
    finishes << [split_region.index { _1.include?('S') }, split_region[split_region.index { _1.include?('S') }].index('S')]
  end
  instructions << dijkstra(region, starts, finishes)
end
p instructions.reduce(1, :*)
