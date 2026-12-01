input = File.read(File.basename(__FILE__).gsub('rb', 'input')).split("\n").map(&:to_i)

ids = input.tally.sort_by { _2 }

p ids.last(3).map(&:first).reduce(1, :*)
p ids.first(3).map(&:first).reduce(1, :*)
