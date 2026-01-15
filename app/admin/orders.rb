ActiveAdmin.register Order do
  permit_params :customer_id, :status, :total_amount,
                order_items_attributes: [ :id, :product_id, :quantity, :price, :_destroy ]

  # ========================================
  # SCOPES - Tabs for filtering by status
  # ========================================
  scope :all, default: true
  scope :pending
  scope :paid
  scope :shipped
  scope :cancelled

  # ========================================
  # INDEX PAGE
  # ========================================
  index do
    selectable_column
    id_column

    column :order_number do |order|
      link_to order.order_number, admin_order_path(order)
    end

    column :customer do |order|
      link_to order.customer.full_name, admin_customer_path(order.customer)
    end

    column :status do |order|
      status_class = case order.status
      when "pending" then "warning"
      when "paid" then "ok"
      when "shipped" then "yes"
      when "cancelled" then "error"
      end
      status_tag order.status, class: status_class
    end

    column :total_amount do |order|
      number_to_currency(order.total_amount)
    end

    column "Items" do |order|
      order.order_items.count
    end

    column :created_at do |order|
      order.created_at.strftime("%b %d, %Y")
    end

    actions
  end

  # ========================================
  # FILTERS
  # ========================================
  filter :order_number
  filter :customer, as: :select, collection: -> { Customer.order(:full_name) }
  filter :status, as: :select, collection: [ "pending", "paid", "shipped", "cancelled" ]
  filter :total_amount
  filter :created_at

  # ========================================
  # FORM - With Nested Order Items
  # ========================================
  form do |f|
    f.inputs "Order Information" do
      f.input :customer,
              as: :select,
              collection: Customer.order(:full_name).map { |c| [ c.full_name, c.id ] },
              include_blank: false,
              hint: "Select the customer for this order"

      f.input :status,
              as: :select,
              collection: [ "pending", "paid", "shipped", "cancelled" ],
              include_blank: false
    end

    # Nested form for order items
    f.inputs "Order Items" do
      f.has_many :order_items, allow_destroy: true, new_record: "Add Item" do |item|
        item.input :product,
                   as: :select,
                   collection: Product.active.order(:name).map { |p| [ "#{p.name} - #{number_to_currency(p.price)}", p.id ] }

        item.input :quantity,
                   min: 1,
                   hint: "Number of units"

        item.input :price,
                   hint: "Price per unit (auto-filled from product)"
      end
    end

    f.actions
  end

# ========================================
# SHOW PAGE
# ========================================
# ========================================
# SHOW PAGE
# ========================================
show do
  # Quick Actions Panel (moved to top for better UX)
  panel "Quick Actions" do
    div class: "flex gap-3 flex-wrap" do
      [ "pending", "paid", "shipped", "cancelled" ].each do |new_status|
        next if order.status == new_status

        status_colors = {
          "pending"   => "bg-yellow-500 hover:bg-yellow-600",
          "paid"      => "bg-green-500 hover:bg-green-600",
          "shipped"   => "bg-blue-500 hover:bg-blue-600",
          "cancelled" => "bg-red-500 hover:bg-red-600"
        }

        button_to "Mark as #{new_status.titleize}",
                  admin_order_path(order),
                  method: :patch,
                  params: { order: { status: new_status } },
                  form: { style: "display: inline-block;" },
                  class: "#{status_colors[new_status]} text-white px-4 py-2 rounded-lg font-medium transition duration-200 shadow-sm hover:shadow-md"
      end
    end
  end

  # Order Details Panel
  panel "Order Details" do
    attributes_table_for order do
      row :id do |o|
        span o.id, class: "font-mono text-gray-600"
      end

      row :order_number do |o|
        strong o.order_number, class: "text-lg font-semibold text-gray-800"
      end

      row :customer do |o|
        link_to o.customer.full_name, admin_customer_path(o.customer),
                class: "text-blue-600 hover:text-blue-800 hover:underline font-medium transition"
      end

      row :status do |o|
        status_colors = {
          "pending"   => "bg-yellow-100 text-yellow-800 border-yellow-300",
          "paid"      => "bg-green-100 text-green-800 border-green-300",
          "shipped"   => "bg-blue-100 text-blue-800 border-blue-300",
          "cancelled" => "bg-red-100 text-red-800 border-red-300"
        }

        status_icons = {
          "pending"   => "⏱️",
          "paid"      => "✅",
          "shipped"   => "📦",
          "cancelled" => "❌"
        }

        div class: "inline-flex items-center gap-2" do
          span status_icons[o.status] || "⚪"
          span o.status.titleize,
               class: "px-4 py-2 rounded-full font-semibold border-2 #{status_colors[o.status] || 'bg-gray-100 text-gray-800 border-gray-300'} inline-block"
        end
      end

      row :total_amount do |o|
        div class: "text-2xl font-bold text-blue-900 bg-blue-50 inline-block px-4 py-2 rounded-lg border-2 border-blue-200" do
          number_to_currency(o.total_amount)
        end
      end

      row :created_at do |o|
        div class: "flex flex-col" do
          span o.created_at.strftime("%B %d, %Y"), class: "font-semibold text-gray-800"
          span o.created_at.strftime("%I:%M %p"), class: "text-sm text-gray-500"
        end
      end

      row :updated_at do |o|
        div class: "flex flex-col" do
          span o.updated_at.strftime("%B %d, %Y"), class: "font-semibold text-gray-800"
          span o.updated_at.strftime("%I:%M %p"), class: "text-sm text-gray-500"
          span "(#{time_ago_in_words(o.updated_at)} ago)", class: "text-xs text-gray-400 italic"
        end
      end
    end
  end

  # Order Items Panel
  panel "Order Items" do
    div class: "overflow-x-auto" do
      table class: "min-w-full divide-y divide-gray-200 border border-gray-200 rounded-lg" do
        thead class: "bg-gray-50" do
          tr do
            th "Product", class: "px-6 py-3 text-left text-xs font-semibold text-gray-700 uppercase tracking-wider"
            th "SKU", class: "px-6 py-3 text-left text-xs font-semibold text-gray-700 uppercase tracking-wider"
            th "Quantity", class: "px-6 py-3 text-center text-xs font-semibold text-gray-700 uppercase tracking-wider"
            th "Unit Price", class: "px-6 py-3 text-right text-xs font-semibold text-gray-700 uppercase tracking-wider"
            th "Subtotal", class: "px-6 py-3 text-right text-xs font-semibold text-gray-700 uppercase tracking-wider"
          end
        end
        tbody class: "bg-white divide-y divide-gray-200" do
          order.order_items.each do |item|
            tr class: "hover:bg-gray-50 transition" do
              td class: "px-6 py-4 whitespace-nowrap" do
                link_to item.product.name, admin_product_path(item.product),
                        class: "text-blue-600 hover:text-blue-800 hover:underline font-medium"
              end
              td class: "px-6 py-4 whitespace-nowrap" do
                code item.product.sku, class: "bg-gray-100 px-2 py-1 rounded text-sm font-mono text-gray-700"
              end
              td class: "px-6 py-4 whitespace-nowrap text-center" do
                span item.quantity, class: "inline-flex items-center justify-center bg-blue-100 text-blue-800 rounded-full px-3 py-1 text-sm font-semibold"
              end
              td class: "px-6 py-4 whitespace-nowrap text-right text-gray-900 font-medium" do
                number_to_currency(item.price)
              end
              td class: "px-6 py-4 whitespace-nowrap text-right text-gray-900 font-semibold" do
                number_to_currency(item.quantity * item.price)
              end
            end
          end
        end
      end
    end

    # Total Section
    div class: "mt-6 flex justify-end" do
      div class: "bg-gradient-to-r from-blue-50 to-blue-100 border-2 border-blue-300 rounded-lg px-6 py-4 shadow-md" do
        div class: "flex items-center gap-4" do
          span "Total Amount:", class: "text-gray-700 font-semibold text-lg"
          span number_to_currency(order.total_amount),
               class: "text-3xl font-bold text-blue-900"
        end
      end
    end
  end

  # Order Timeline/Activity (Optional - nice addition)
  panel "Order Timeline", class: "mt-6" do
    div class: "space-y-4" do
      div class: "flex items-start gap-3" do
        div class: "flex-shrink-0 w-10 h-10 bg-green-100 rounded-full flex items-center justify-center" do
          span "📝", class: "text-lg"
        end
        div do
          div class: "font-semibold text-gray-800" do
            "Order Created"
          end
          div class: "text-sm text-gray-500" do
            order.created_at.strftime("%B %d, %Y at %I:%M %p")
          end
        end
      end

      if order.updated_at != order.created_at
        div class: "flex items-start gap-3" do
          div class: "flex-shrink-0 w-10 h-10 bg-blue-100 rounded-full flex items-center justify-center" do
            span "🔄", class: "text-lg"
          end
          div do
            div class: "font-semibold text-gray-800" do
              "Last Updated"
            end
            div class: "text-sm text-gray-500" do
              "#{order.updated_at.strftime('%B %d, %Y at %I:%M %p')} (#{time_ago_in_words(order.updated_at)} ago)"
            end
          end
        end
      end

      # Current Status
      div class: "flex items-start gap-3" do
        status_bg = {
          "pending"   => "bg-yellow-100",
          "paid"      => "bg-green-100",
          "shipped"   => "bg-blue-100",
          "cancelled" => "bg-red-100"
        }

        div class: "flex-shrink-0 w-10 h-10 #{status_bg[order.status] || 'bg-gray-100'} rounded-full flex items-center justify-center" do
          case order.status
          when "pending"
            span "⏱️", class: "text-lg"
          when "paid"
            span "💰", class: "text-lg"
          when "shipped"
            span "🚚", class: "text-lg"
          when "cancelled"
            span "🚫", class: "text-lg"
          end
        end
        div do
          div class: "font-semibold text-gray-800" do
            "Current Status: #{order.status.titleize}"
          end
          div class: "text-sm text-gray-500" do
            "Order is currently #{order.status}"
          end
        end
      end
    end
  end
end

  # ========================================
  # CSV EXPORT
  # ========================================
  csv do
    column :id
    column :order_number
    column("Customer") { |order| order.customer.full_name }
    column("Customer Email") { |order| order.customer.email }
    column :status
    column :total_amount
    column("Items Count") { |order| order.order_items.count }
    column :created_at
  end
end
