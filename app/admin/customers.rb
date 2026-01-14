ActiveAdmin.register Customer do
  permit_params :full_name, :email, :phone

  # ========================================
  # INDEX PAGE
  # ========================================
  index do
    selectable_column
    id_column

    column :full_name do |customer|
      strong customer.full_name
    end

    column :email do |customer|
      mail_to customer.email
    end

    column :phone

    column "Total Orders" do |customer|
      customer.orders.count
    end

    column "Total Spent" do |customer|
      number_to_currency(customer.total_spent)
    end

    column :created_at do |customer|
      customer.created_at.strftime("%b %d, %Y")
    end

    actions
  end

  # ========================================
  # FILTERS
  # ========================================
  filter :full_name
  filter :email
  filter :phone
  filter :created_at

  # ========================================
  # FORM
  # ========================================
  form do |f|
    f.inputs "Customer Information" do
      f.input :full_name,
              placeholder: "John Doe",
              hint: "Customer's full name"

      f.input :email,
              placeholder: "customer@example.com",
              hint: "Must be unique"

      f.input :phone,
              placeholder: "+1 (555) 123-4567",
              hint: "Contact phone number"
    end

    f.actions
  end

  # ========================================
  # SHOW PAGE
  # ========================================
  show do
    panel "Customer Details" do
      attributes_table_for customer do
        row :id
        row :full_name do |c|
          strong c.full_name
        end
        row :email do |c|
          mail_to c.email
        end
        row :phone
        row :created_at
        row :updated_at
      end
    end

    # Show customer statistics
    panel "Order Statistics" do
      attributes_table_for customer do
        row "Total Orders" do |c|
          c.orders.count
        end
        row "Completed Orders" do |c|
          c.completed_orders_count
        end
        row "Total Spent" do |c|
          number_to_currency(c.total_spent)
        end
      end
    end

    # Show related orders (we'll enable this after creating orders)
    panel "Recent Orders" do
      if customer.orders.any?
        table_for customer.orders.order(created_at: :desc).limit(5) do
          column "Order #" do |order|
            link_to order.order_number, admin_order_path(order)
          end
          column :status do |order|
            status_tag order.status
          end
          column :total_amount do |order|
            number_to_currency(order.total_amount)
          end
          column :created_at
        end
      else
        div class: "blank_slate_container" do
          span class: "blank_slate" do
            "No orders yet for this customer"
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
    column :full_name
    column :email
    column :phone
    column :created_at
    column :updated_at
    column("Total Orders") { |customer| customer.orders.count }
    column("Total Spent") { |customer| customer.total_spent }
  end
end
