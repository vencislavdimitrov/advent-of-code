require 'algorithms'
input = File.read(File.basename(__FILE__).gsub('rb', 'input')).split("\n\n\n")
rooms = input.map { room = _1.split("\n\n"); [room[0][6], { recursive: room[1].split("\n"), mundane: room[2].split("\n") }] }.to_h

SIZE = rooms.values.first[:mundane].size
MID = SIZE / 2
DIRS = [[0, 1], [1, 0], [0, -1], [-1, 0]]

DOORS = [[0, MID], [SIZE - 1, MID], [MID, 0], [MID, SIZE - 1]]
EXITS = [[-1, 0, 1], [1, 0, 0], [0, -1, 3], [0, 1, 2]]

def inside?(r, c)
  r.between?(0, SIZE - 1) && c.between?(0, SIZE - 1)
end

def dijkstra(start, neighbours)
  dist = Hash.new { Float::INFINITY }
  visited = {}
  unvisited = Containers::MinHeap.new
  unvisited << [0, start]
  dist[start] = 0

  until unvisited.empty?
    cost, current = unvisited.pop
    next if visited[current]

    visited[current] = true

    neighbours.call(current).each do |step, step_cost|
      if cost + step_cost < dist[step]
        dist[step] = cost + step_cost
        unvisited << [dist[step], step]
      end
    end
  end
  dist
end

levels = rooms.transform_values do |room|
  grid = room[:mundane]
  neighbours = lambda do |(r, c)|
    DIRS.map { |dr, dc| [[r + dr, c + dc], 1] }
        .select { |(nr, nc), _| inside?(nr, nc) && grid[nr][nc] == '.' }
  end
  DOORS.map { |door| dist = dijkstra(door, neighbours); DOORS.map { dist[_1] } }
end

9.times do
  previous = levels
  levels = rooms.transform_values do |room|
    grid = room[:recursive]
    neighbours = lambda do |(r, c, door)|
      across = previous[grid[r][c]][door]
      steps = (0...4).filter_map { |other| [[r, c, other], across[other]] if other != door && across[other].finite? }
      dr, dc, entered = EXITS[door]
      steps << [[r + dr, c + dc, entered], 1] if inside?(r + dr, c + dc)
      steps
    end
    block_doors = DOORS.each_with_index.map { |(r, c), door| [r, c, door] }
    block_doors.map { |door| dist = dijkstra(door, neighbours); block_doors.map { dist[_1] } }
  end
end

p levels['T'][2][3]
