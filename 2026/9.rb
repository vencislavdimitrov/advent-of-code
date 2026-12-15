input = File.read(File.basename(__FILE__).gsub('rb', 'input')).split("\n")

def time(board)
  el = {
    '|' => 2,
    '-' => 3,
    'F' => 5,
    '7' => 7,
    'L' => 11,
    'J' => 13,
    '.' => 0,
    '#' => 0
  }

  time = 0
  (0...board.size).each do |i|
    (0...board[i].size).each do |j|
      time += (i + 1000 * (j - 1)) * el[board[i][j]]
    end
  end
  time
end

input = ['#' * input[0].size] + input + ['#' * input[0].size]
(0...input.size).each do |i|
  input[i] = '#' + input[i] + '#'
end

UP_YES    = '[|F7.]'
UP_NO     = '[#\-LJ.]'
LEFT_YES  = '[\-FL.]'
LEFT_NO   = '[#|7J.]'
RIGHT_YES = '[\-7J.]'
RIGHT_NO  = '[#|FL.]'
DOWN_YES  = '[|LJ.]'
DOWN_NO   = '[#\-F7.]'

FIXES = {
  '|' => [UP_YES, LEFT_NO,  RIGHT_NO,  DOWN_YES],
  '-' => [UP_NO,  LEFT_YES, RIGHT_YES, DOWN_NO],
  'F' => [UP_NO,  LEFT_NO,  RIGHT_YES, DOWN_YES],
  '7' => [UP_NO,  LEFT_YES, RIGHT_NO,  DOWN_YES],
  'L' => [UP_YES, LEFT_NO,  RIGHT_YES, DOWN_NO],
  'J' => [UP_YES, LEFT_YES, RIGHT_NO,  DOWN_NO],
}.transform_values { |k| Regexp.new('\A' + k.join + '\z') }

# [di, dj] offsets each pipe connects to (i = row, j = column)
CONNECTS = {
  '|' => [[-1, 0], [1, 0]],
  '-' => [[0, -1], [0, 1]],
  'F' => [[1, 0], [0, 1]],
  '7' => [[1, 0], [0, -1]],
  'L' => [[-1, 0], [0, 1]],
  'J' => [[-1, 0], [0, -1]],
}

# Follow pipes from (i, j) going (di, dj); return the first cell that isn't a pipe
# continuing the path (a '.', or (i, j) itself if we came back round).
def path_end(board, i, j, di, dj)
  ci, cj = i, j
  loop do
    ci += di
    cj += dj
    return [ci, cj] if ci == i && cj == j

    ends = CONNECTS[board[ci][cj]] or return [ci, cj]
    di, dj = (ends - [[-di, -dj]]).first
  end
end

# Placing `pipe` at (i, j) closes a loop if both its openings lead to the same cell:
# back to (i, j), or to one '.' that would then have to join both ends.
def closes_loop?(board, i, j, pipe)
  a, b = CONNECTS[pipe].map { |di, dj| path_end(board, i, j, di, dj) }
  a == b || a == [i, j]
end

def candidates(input, i, j, check_loops = false)
  neighbours = input[i-1][j] + input[i][j-1] + input[i][j+1] + input[i+1][j]
  cands = FIXES.select { |_, re| neighbours =~ re }.keys
  return cands unless check_loops

  # a loop may only close on the very last dots
  cands.reject { |c| closes_loop?(input, i, j, c) && input.sum { |row| row.count('.') } > 2 }
end

def fix(board, check_loops = false)
  total_fixes = 0

  (1...board.size - 1).each do |i|
    (1...board[i].size - 1).each do |j|
      next if board[i][j] != '.'

      cands = candidates(board, i, j, check_loops)
      if cands.size == 1
        board[i][j] = cands[0]
        total_fixes += 1
      end
    end
  end
  total_fixes
end

board = input.map(&:dup)
loop do
  break if fix(board).zero?
end
p time(board)

def closed(board)
  pipes = []
  board.each_with_index do |row, i|
    row.each_char.with_index { |c, j| pipes << [i, j] if CONNECTS.key?(c) }
  end
  return false if pipes.empty?

  start = pipes.first
  cur = start
  dir = CONNECTS[board[cur[0]][cur[1]]].first
  steps = 0
  loop do
    cur = [cur[0] + dir[0], cur[1] + dir[1]]
    came_from = [-dir[0], -dir[1]]
    ends = CONNECTS[board[cur[0]][cur[1]]]
    return false unless ends&.include?(came_from)

    steps += 1
    break if cur == start

    dir = (ends - [came_from]).first
  end

  steps == pipes.size
end

def fix_all(board)
  loop do
    break if fix(board, true).zero?
  end

  best = nil
  (1...board.size - 1).each do |i|
    (1...board[i].size - 1).each do |j|
      next if board[i][j] != '.'

      cands = candidates(board, i, j, true)
      return nil if cands.empty?

      best = [i, j, cands] if best.nil? || cands.size < best[2].size
    end
  end

  return closed(board) ? board : nil if best.nil?

  i, j, cands = best
  cands.each do |c|
    attempt = board.map(&:dup)
    attempt[i][j] = c
    fixed = fix_all(attempt)
    return fixed if fixed
  end
  nil
end

fixed = fix_all(input.map(&:dup))
p time(fixed)

