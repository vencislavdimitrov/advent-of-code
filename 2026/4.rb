input = File.read(File.basename(__FILE__).gsub('rb', 'input')).split("\n")

def find_instructions(bar_code)
  if bar_code[0] == '?'
    return 1 if bar_code.length == 1
    return find_instructions(bar_code[1..])
  end

  (1...bar_code.length).each do |i|
    return i if check(bar_code, bar_code[...i])
  end
  bar_code.length
end

def check(code, pattern)
  pattern_copy = pattern.chars
  (0...code.length).each do |i|
    if pattern_copy[i % pattern.length] == '?'
      pattern_copy[i % pattern.length] = code[i]
    end

    next if code[i] == '?' || code[i] == pattern_copy[i % pattern.length]

    return false
  end

  true
end

p input.map { find_instructions _1 }.sum
p find_instructions(input.join)
