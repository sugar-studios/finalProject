STATUSES = ["Placed", "Paid", "Shipped", "Delivered", "Cancelled", "Refunded"]
ACTIONS = ["pay", "ship", "deliver", "cancel", "refund"]

RULES = {
  "Placed" => { "pay" => "Paid", "cancel" => "Cancelled" },
  "Paid" => { "ship" => "Shipped", "cancel" => "Refunded" },
  "Shipped" => { "deliver" => "Delivered" },
  "Delivered" => { "refund" => "Refunded" },
  "Cancelled" => {},
  "Refunded" => {}
}

# Stops the program if a status or action is added but not handled in RULES
STATUSES.each do |status|
  if !RULES.key?(status)
    raise "Status #{status} has no rules"
  end
end

RULES.each do |status, moves|
  moves.each do |action, new_status|
    if !ACTIONS.include?(action) || !STATUSES.include?(new_status)
      raise "Bad rule: #{action} from #{status}"
    end
  end
end

def ask(prompt)
  print prompt
  input = gets
  if input.nil?
    puts
    exit
  end
  input.strip
end

# Picks a random 4 digit id that no other order is using
def new_id(orders)
  id = rand(1000..9999)
  while orders.key?(id)
    id = rand(1000..9999)
  end
  id
end

def add_order(orders)
  item = ask("Item name: ")
  while item.empty?
    item = ask("Item name cannot be blank. Item name: ")
  end

  id = new_id(orders)
  orders[id] = { item: item, status: "Placed", history: [] }
  puts "Order #{id} for #{item} created with status Placed."
end

# Tries to move an order to a new status and returns an error, or nil if it worked
def change_status(order, new_status)
  current = order[:status]

  if !STATUSES.include?(new_status)
    return "#{new_status} is not a status. Choose from: #{STATUSES.join(', ')}"
  end

  if RULES[current].empty?
    return "#{current} is final, it cannot be changed."
  end

  action = RULES[current].key(new_status)
  if action.nil?
    return "A #{current} order cannot become #{new_status}."
  end

  order[:status] = new_status
  order[:history] << [action, current, new_status]
  nil
end

def update_order(orders)
  if orders.empty?
    puts "There are no orders yet."
    return
  end

  puts "Orders:"
  orders.each do |id, order|
    puts "  #{id}  #{order[:item]}  #{order[:status]}"
  end

  order = nil
  while order.nil?
    input = ask("Order id (or back): ")
    return if input.downcase == "back"

    if orders.key?(input.to_i)
      order = orders[input.to_i]
    else
      puts "No order with id #{input}."
    end
  end

  puts "Current status: #{order[:status]}"
  if order[:history].any?
    puts "History:"
    order[:history].each do |action, old_status, new_status|
      puts "  #{action}: #{old_status} -> #{new_status}"
    end
  end

  loop do
    input = ask("New status (or back): ")
    return if input.downcase == "back"

    error = change_status(order, input.capitalize)
    if error.nil?
      puts "Order updated to #{order[:status]}."
      return
    end
    puts "Failed: #{error}"
  end
end

orders = {}

loop do
  puts
  puts "1) Add new order"
  puts "2) Update order"
  puts "3) Exit"
  choice = ask("Choose: ")

  if choice == "1"
    add_order(orders)
  elsif choice == "2"
    update_order(orders)
  elsif choice == "3"
    break
  else
    puts "Please type 1, 2 or 3."
  end
end
