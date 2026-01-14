ActiveAdmin.register Product do
  permit_params :name, :sku, :price, :stock, :status

  # ========================================
  # CUSTOM ACTIONS IN HEADER
  # ========================================
  action_item :import, only: :index do
    link_to "Import Products", "#", class: "button secondary"
  end

  action_item :export, only: :index do
    link_to "Export CSV", "#", class: "button secondary"
  end

  # ========================================
  # INDEX PAGE - Customized List View
  # ========================================
  index do
    selectable_column
    id_column

    column :name do |product|
      div class: "product-name-cell" do
        strong product.name
      end
    end

    column :sku do |product|
      span product.sku, class: "monospace"
    end

    column :price do |product|
      div class: "price-cell" do
        number_to_currency(product.price)
      end
    end

    column :stock do |product|
      stock_class = case
      when product.stock == 0
                      "no"
      when product.stock < 10
                      "warning"
      else
                      "yes"
      end

      status_tag(
        "#{product.stock} units",
        class: stock_class
      )
    end

    column :status do |product|
      status_tag product.status, class: product.status
    end

    column :created_at do |product|
      div do
        div time_ago_in_words(product.created_at) + " ago"
        div product.created_at.strftime("%b %d, %Y"), style: "font-size: 0.8em; color: #999;"
      end
    end

    actions defaults: true do |product|
      # Add custom action links
      link_to "Duplicate", "#", class: "member_link"
    end
  end

  # ========================================
  # CUSTOM SCOPES (Tabs above the table)
  # ========================================
  scope :all, default: true
  scope :active
  scope :archived
  scope :low_stock, -> { where("stock < ?", 10) }

  # ========================================
  # FILTERS
  # ========================================
  filter :name
  filter :sku
  filter :status, as: :select, collection: [ "active", "archived" ]
  filter :price
  filter :stock
  filter :created_at

  # ========================================
  # FORM - Create/Edit with Custom Layout
  # ========================================
  form do |f|
    f.inputs "Product Information" do
      f.input :name,
              placeholder: "Enter product name",
              hint: "The display name for this product"

      f.input :sku,
              placeholder: "SKU-001",
              hint: "Unique product identifier"
    end

    f.inputs "Pricing & Inventory" do
      f.input :price,
              min: 0.01,
              step: 0.01,
              hint: "Price in USD"

      f.input :stock,
              min: 0,
              hint: "Current stock quantity"
    end

    f.inputs "Status" do
      f.input :status,
              as: :select,
              collection: [ "active", "archived" ],
              include_blank: false,
              hint: "Active products are visible to customers"
    end

    f.actions do
      f.action :submit, label: "Save Product"
      f.action :cancel, label: "Cancel"
    end
  end

  # ========================================
  # SHOW PAGE - Detail View with Custom Panels
  # ========================================
  show do
    # Add action buttons at top
    div class: "action_items" do
      span link_to "Edit Product", edit_admin_product_path(product), class: "button"
      span link_to "Delete Product", admin_product_path(product),
                   method: :delete,
                   data: { confirm: "Are you sure?" },
                   class: "button"
    end

    # Main product details panel
    panel "Product Details" do
      attributes_table_for product do
        row :id
        row :name do |p|
          strong p.name
        end
        row :sku do |p|
          span p.sku, style: "font-family: monospace; background: #f3f4f6; padding: 2px 6px; border-radius: 3px;"
        end
        row :price do |p|
          div style: "font-size: 1.5em; color: #1e40af; font-weight: 600;" do
            number_to_currency(p.price)
          end
        end
        row :stock do |p|
          stock_class = case
          when p.stock == 0
                          "no"
          when p.stock < 10
                          "warning"
          else
                          "yes"
          end

          status_tag("#{p.stock} units in stock", class: stock_class)
        end
        row :status do |p|
          status_tag p.status, class: p.status
        end
      end
    end

    # Timestamps panel
    panel "Timestamps" do
      attributes_table_for product do
        row :created_at do |p|
          "#{p.created_at.strftime('%B %d, %Y at %I:%M %p')} (#{time_ago_in_words(p.created_at)} ago)"
        end
        row :updated_at do |p|
          "#{p.updated_at.strftime('%B %d, %Y at %I:%M %p')} (#{time_ago_in_words(p.updated_at)} ago)"
        end
      end
    end

    # You can add custom panels with statistics
    panel "Inventory Alert" do
      if product.low_stock?
        div class: "flash flash_alert" do
          "⚠️ Low stock! Only #{product.stock} units remaining."
        end
      else
        div class: "flash flash_notice" do
          "✓ Stock level is healthy"
        end
      end
    end

    # Active Admin Comments (if enabled)
    # active_admin_comments
  end

  # ========================================
  # CUSTOM CSV EXPORT
  # ========================================
  csv do
    column :id
    column :name
    column :sku
    column :price
    column :stock
    column :status
    column :created_at
    column :updated_at
  end

  # ========================================
  # BATCH ACTIONS
  # ========================================
  batch_action :mark_as_active do |ids|
    Product.where(id: ids).update_all(status: "active")
    redirect_to collection_path, notice: "Products marked as active"
  end

  batch_action :mark_as_archived do |ids|
    Product.where(id: ids).update_all(status: "archived")
    redirect_to collection_path, notice: "Products archived"
  end

  # ========================================
  # CUSTOM CONTROLLER ACTIONS (Optional)
  # ========================================
  member_action :duplicate, method: :post do
    original = Product.find(params[:id])
    new_product = original.dup
    new_product.sku = "#{original.sku}-COPY"
    new_product.name = "#{original.name} (Copy)"

    if new_product.save
      redirect_to admin_product_path(new_product), notice: "Product duplicated successfully"
    else
      redirect_to admin_product_path(original), alert: "Failed to duplicate product"
    end
  end

  # ========================================
  # CUSTOM COLLECTION ACTION (Optional - shows custom content)
  # ========================================
  collection_action :inventory_report, method: :get do
    @low_stock = Product.where("stock < ?", 10).count
    @out_of_stock = Product.where(stock: 0).count
    @total_value = Product.sum("price * stock")
    @total_products = Product.count
    @active_products = Product.where(status: "active").count

    # This will look for app/views/admin/products/inventory_report.html.erb
    # Or you can render inline:
    render layout: "active_admin" do
      div class: "inventory-report" do
        panel "Inventory Summary" do
          div class: "stat-grid" do
            div class: "stat-box" do
              span @total_products, class: "stat-number"
              span "Total Products", class: "stat-label"
            end
            div class: "stat-box" do
              span @active_products, class: "stat-number"
              span "Active Products", class: "stat-label"
            end
            div class: "stat-box" do
              span @low_stock, class: "stat-number"
              span "Low Stock Items", class: "stat-label"
            end
            div class: "stat-box" do
              span @out_of_stock, class: "stat-number"
              span "Out of Stock", class: "stat-label"
            end
            div class: "stat-box" do
              span number_to_currency(@total_value), class: "stat-number"
              span "Total Inventory Value", class: "stat-label"
            end
          end
        end
      end
    end
  end

  # Add action item to access the inventory report
  action_item :inventory_report, only: :index do
    link_to "Inventory Report", inventory_report_admin_products_path, class: "button"
  end
end
