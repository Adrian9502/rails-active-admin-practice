# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
# AdminUser.create!(email: 'admin@example.com', password: 'password', password_confirmation: 'password') if Rails.env.development?

# Clear existing data (be careful in production!)
puts "🗑️  Cleaning database..."
OrderItem.destroy_all
Order.destroy_all
Customer.destroy_all
Product.destroy_all

puts "\n📦 Creating Products..."

# Create products with varied stock levels
products_data = [
  { name: "MacBook Pro 16\"", sku: "LAP-001", price: 2499.99, stock: 15, status: "active" },
  { name: "iPhone 15 Pro", sku: "PHN-001", price: 999.99, stock: 45, status: "active" },
  { name: "iPad Air", sku: "TAB-001", price: 599.99, stock: 8, status: "active" }, # Low stock
  { name: "AirPods Pro", sku: "AUD-001", price: 249.99, stock: 67, status: "active" },
  { name: "Magic Mouse", sku: "ACC-001", price: 79.99, stock: 3, status: "active" }, # Low stock
  { name: "USB-C Cable", sku: "CBL-001", price: 19.99, stock: 150, status: "active" },
  { name: "MacBook Air M1", sku: "LAP-002", price: 999.99, stock: 0, status: "active" }, # Out of stock
  { name: "Apple Watch Series 9", sku: "WTC-001", price: 399.99, stock: 28, status: "active" },
  { name: "HomePod Mini", sku: "SPK-001", price: 99.99, stock: 42, status: "active" },
  { name: "Old iPhone X", sku: "PHN-OLD", price: 299.99, stock: 5, status: "archived" }, # Archived
  { name: "Wireless Charger", sku: "CHG-001", price: 49.99, stock: 88, status: "active" }
]

products = products_data.map do |data|
  product = Product.create!(data)
  puts "  ✅ Created: #{product.name} (Stock: #{product.stock})"
  product
end

puts "\n👥 Creating Customers..."

customers_data = [
  { full_name: "John Smith", email: "john.smith@example.com", phone: "+1 (555) 123-4567" },
  { full_name: "Sarah Johnson", email: "sarah.j@example.com", phone: "+1 (555) 234-5678" },
  { full_name: "Michael Chen", email: "m.chen@example.com", phone: "+1 (555) 345-6789" },
  { full_name: "Emily Rodriguez", email: "emily.r@example.com", phone: "+1 (555) 456-7890" },
  { full_name: "David Kim", email: "david.kim@example.com", phone: "+1 (555) 567-8901" }
]

customers = customers_data.map do |data|
  customer = Customer.create!(data)
  puts "  ✅ Created: #{customer.full_name}"
  customer
end

puts "\n🛒 Creating Orders with Items..."

# Order 1 - Pending order with multiple items
order1 = Order.create!(
  customer: customers[0],
  status: "pending"
)
OrderItem.create!([
  { order: order1, product: products[0], quantity: 1, price: products[0].price }, # MacBook
  { order: order1, product: products[3], quantity: 2, price: products[3].price }  # AirPods x2
])
puts "  ✅ Created Order: #{order1.order_number} - #{order1.status} - Total: $#{order1.total_amount}"

# Order 2 - Paid order
order2 = Order.create!(
  customer: customers[1],
  status: "paid"
)
OrderItem.create!([
  { order: order2, product: products[1], quantity: 2, price: products[1].price }, # iPhone x2
  { order: order2, product: products[5], quantity: 3, price: products[5].price }  # Cables x3
])
puts "  ✅ Created Order: #{order2.order_number} - #{order2.status} - Total: $#{order2.total_amount}"

# Order 3 - Shipped order
order3 = Order.create!(
  customer: customers[2],
  status: "shipped"
)
OrderItem.create!([
  { order: order3, product: products[7], quantity: 1, price: products[7].price }, # Apple Watch
  { order: order3, product: products[10], quantity: 1, price: products[10].price } # Charger
])
puts "  ✅ Created Order: #{order3.order_number} - #{order3.status} - Total: $#{order3.total_amount}"

# Order 4 - Cancelled order
order4 = Order.create!(
  customer: customers[3],
  status: "cancelled"
)
OrderItem.create!([
  { order: order4, product: products[2], quantity: 1, price: products[2].price } # iPad
])
puts "  ✅ Created Order: #{order4.order_number} - #{order4.status} - Total: $#{order4.total_amount}"

# Order 5 - Large pending order
order5 = Order.create!(
  customer: customers[4],
  status: "pending"
)
OrderItem.create!([
  { order: order5, product: products[0], quantity: 2, price: products[0].price }, # MacBook x2
  { order: order5, product: products[1], quantity: 3, price: products[1].price }, # iPhone x3
  { order: order5, product: products[3], quantity: 5, price: products[3].price }, # AirPods x5
  { order: order5, product: products[5], quantity: 10, price: products[5].price } # Cables x10
])
puts "  ✅ Created Order: #{order5.order_number} - #{order5.status} - Total: $#{order5.total_amount}"

puts "\n" + "="*60
puts "✨ SEED DATA SUMMARY"
puts "="*60
puts "📦 Products created: #{Product.count}"
puts "   - Active: #{Product.active.count}"
puts "   - Archived: #{Product.archived.count}"
puts "   - Low stock: #{Product.low_stock.count}"
puts "   - Out of stock: #{Product.where(stock: 0).count}"
puts "\n👥 Customers created: #{Customer.count}"
puts "\n🛒 Orders created: #{Order.count}"
puts "   - Pending: #{Order.pending.count}"
puts "   - Paid: #{Order.paid.count}"
puts "   - Shipped: #{Order.shipped.count}"
puts "   - Cancelled: #{Order.cancelled.count}"
puts "\n📋 Order Items created: #{OrderItem.count}"
puts "\n💰 Total Revenue: $#{Order.sum(:total_amount).round(2)}"
puts "="*60
puts "\n🎉 Seed data created successfully!"
puts "Visit: http://localhost:3000/admin"
