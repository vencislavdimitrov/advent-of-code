input = File.read(File.basename(__FILE__).gsub('rb', 'input')).split("\n").map { _1.split('-') }.map { [_1[0].to_i, _1[1].split(',').map(&:to_i)] }.to_h

grid = {}
(input.values.flatten + input.keys).each do |light|
  grid[light] = ((input[light] || []) + input.select { _2.include? light }.map(&:first)).uniq
end

def min_path(grid, light)
  queue = [[light, 0]]
  visited = Set.new

  until queue.empty?
    cur, dist = queue.shift

    next if visited.include?(cur)
    visited << cur

    return dist if grid[cur].size < 4

    queue += grid[cur].select { !visited.include?(_1) }.map { [_1, dist + 1] }
  end
end
p grid.keys.select { |light| min_path(grid, light) == 20 }.first

def bfs_path(grid, light, target)
  queue = [[light, 0]]
  visited = Set.new

  until queue.empty?
    cur, dist = queue.shift

    next if visited.include?(cur)
    visited << cur

    return dist if grid[cur].include?(target)

    queue += grid[cur].select { !visited.include?(_1) }.map { [_1, dist + 1] }
  end
end

def solve_manhattan_trilateration(points_with_radii)
  boxes = points_with_radii.map do |x, y, r|
    u = x + y
    v = x - y
    { u_min: u - r, u_max: u + r, v_min: v - r, v_max: v + r }
  end

  u_low  = boxes.map { |b| b[:u_min] }.max
  u_high = boxes.map { |b| b[:u_max] }.min
  v_low  = boxes.map { |b| b[:v_min] }.max
  v_high = boxes.map { |b| b[:v_max] }.min

  return [] if u_low > u_high || v_low > v_high

  u_candidates = boxes.flat_map { |b| [b[:u_min], b[:u_max]] }
                      .select { |u| u.between?(u_low, u_high) }
                      .uniq

  v_candidates = boxes.flat_map { |b| [b[:v_min], b[:v_max]] }
                      .select { |v| v.between?(v_low, v_high) }
                      .uniq

  valid_point = lambda do |u, v|
    boxes.all? do |b|
      on_u_edge = (u == b[:u_min] || u == b[:u_max]) && v.between?(b[:v_min], b[:v_max])
      on_v_edge = (v == b[:v_min] || v == b[:v_max]) && u.between?(b[:u_min], b[:u_max])
      on_u_edge || on_v_edge
    end
  end

  solutions = []

  u_candidates.product(v_candidates).each do |u, v|
    if valid_point.call(u, v)
      solutions << [(u + v) / 2.0, (u - v) / 2.0]
    end
  end

  solutions.uniq.map do |x, y|
    [x % 1 == 0 ? x.to_i : x, y % 1 == 0 ? y.to_i : y]
  end
end
r1 = bfs_path(grid, 1, 2026) + 1
r2 = bfs_path(grid, 2, 2026) + 1
r3 = bfs_path(grid, 3, 2026) + 1


puts solve_manhattan_trilateration([[47, 30, r1], [29, 59, r2], [56, 35, r3]]).first.join(',')
