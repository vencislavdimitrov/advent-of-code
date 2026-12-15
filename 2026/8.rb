input = File.read(File.basename(__FILE__).gsub('rb', 'input')).split("\n").map { _1.split(' ').last }

i = 0
seed = input[0]
password_start = input[1].to_i
password_length = input[2].to_i
password = seed.clone
until password.size > password_start + password_length
  password = password + password[i..i+i].reverse
  i += 1
end
puts password[password_start-1, password_length]


password_start = password_start + 100000000000000

def get_step_number(i, seed)
  j = i - seed.size
  return ((-1 + Math.sqrt(1+8*j))/2).to_i
end

def get_prev(i, seed)
  step = get_step_number(i, seed)
  j = i - seed.size
  offset = j - step*(step+1) / 2

  step + step - offset
end

password = ""

(password_start-1...password_start+password_length-1).each do |i|
    while i > seed.size - 1
        i = get_prev(i, seed)
    end
    password += seed[i]
end
puts password
