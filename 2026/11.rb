input = File.read(File.basename(__FILE__).gsub('rb', 'input'))

acc = 2026
eval(input)
p acc

def norm(intervals)
  intervals = intervals.sort_by(&:first)
  intervals.each_with_object([]) do |(a, b), out|
    if out.any? && a <= out.last[1] + 1
      out.last[1] = [out.last[1], b].max
    else
      out << [a, b]
    end
  end
end

def intersect(intervals, lo, hi)
  intervals.map { |a, b| [[a, lo].max, [b, hi].min] }.select { |a, b| a <= b }
end

target = [[2026, 2026]]
input.split("\n").reverse_each do |line|
  m = line.match(/\Aacc = (?:acc \+ (-?\d+)|(-?\d+) - acc)(?: if acc ([<>]) (-?\d+))?\z/)
  # add, sub, op, k = m.captures

  add = line.match(/acc = acc \+ (-?\d+)/)&.[](1)
  sub = line.match(/acc = (-?\d+) - acc/)&.[](1)
  op, k = line.match(/if acc (<|>) (-?\d+)/)&.captures
  if op.nil?
    cond, other = [-Float::INFINITY, Float::INFINITY], nil
  elsif op == '<'
    cond, other = [-Float::INFINITY, k.to_i - 1], [k.to_i, Float::INFINITY]
  else
    cond, other = [k.to_i + 1, Float::INFINITY], [-Float::INFINITY, k.to_i]
  end
  pre = if add
          i = add.to_i
          target.map { |a, b| [a - i, b - i] }
        else
          i = sub.to_i
          target.map { |a, b| [i - b, i - a] }
        end
  result = intersect(pre, cond[0], cond[1])
  result += intersect(target, other[0], other[1]) if other
  target = norm(result)
end
p target.sum { |a, b| b - a + 1 }
