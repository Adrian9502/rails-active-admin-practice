ActiveAdmin.register OrderItem do
  permit_params :order_id, :product_id, :quantity, :price

  # Make it less prominent in menu
  menu priority: 99, label: "Order Items"

  # ========================================
  # INDEX PAGE
  # ========================================
  index do
    selectable_column
    id_column

    column :order do |item|
      link_to item.order.order_number, admin_order_path(item.order)
    end

    column :product do |item|
      link_to item.product.name, admin_product_path(item.product)
    end

    column :quantity

    column "Unit Price" do |item|
      number_to_currency(item.price)
    end

    column "Subtotal" do |item|
      number_to_currency(item.subtotal)
    end

    column :created_at

    actions
  end

  # ========================================
  # FILTERS
  # ========================================
  filter :order, as: :select, collection: -> { Order.order(created_at: :desc).limit(50).map { |o| [ o.order_number, o.id ] } }
  filter :product, as: :select, collection: -> { Product.order(:name) }
  filter :quantity
  filter :price
  filter :created_at

  # ========================================
  # FORM (Usually you edit via Order, but this allows direct editing)
  # ========================================
  form do |f|
    f.inputs "Order Item Details" do
      f.input :order,
              as: :select,
              collection: Order.order(created_at: :desc).limit(50).map { |o| [ o.order_number, o.id ] }

      f.input :product,
              as: :select,
              collection: Product.active.order(:name)

      f.input :quantity,
              hint: "Number of units"

      f.input :price,
              hint: "Price per unit (will auto-fill from product)"
    end

    f.actions
  end

  # ========================================
  # SHOW PAGE
  # ========================================
  show do
    attributes_table do
      row :id
      row :order do |item|
        link_to item.order.order_number, admin_order_path(item.order)
      end
      row :product do |item|
        link_to item.product.name, admin_product_path(item.product)
      end
      row :quantity
      row "Unit Price" do |item|
        number_to_currency(item.price)
      end
      row "Subtotal" do |item|
        div style: "font-size: 1.3em; font-weight: 600; color: #1e40af;" do
          number_to_currency(item.subtotal)
        end
      end
      row :created_at
      row :updated_at
    end
  end
end
