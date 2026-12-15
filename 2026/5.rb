input = File.read(File.basename(__FILE__).gsub('rb', 'input')).split(' ').map { _1[1...-1] }

def press(value, button)
  new_value = case button
  when /^\d$/ then value == '0' ? button : value + button
  when /^\*\d$/ then (value.to_i * button[1].to_i).to_s
  when /^\/\d$/ then (value.to_i / button[1].to_i).to_s
  when /^\d\-\>\d$/ then value.gsub(/#{button[0]}/, button[-1].to_s)
  when /oct/ then value.to_i.to_s(8)
  when /bksp/ then (value[0..-2].to_i.to_s)
  end

  new_value.size > 4 ? value : new_value
end

def press_all(values, buttons)
  results = Set.new
  values.each do |value|
    buttons.each do |button|
      results << press(value, button)
    end
  end
  results
end

values = Set.new(["0"])
15.times do |i|
  p values.map(&:to_i).sum if i == 3

  current_size = values.size
  values |= press_all(values, input)

  break if values.size == current_size
end

p values.map(&:to_i).sum
