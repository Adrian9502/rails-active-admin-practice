class OrderItem < ApplicationRecord
  # Associations
  belongs_to :order
  belongs_to :product

  # Validations
  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }

  # Custom validation for product uniqueness
  validate :product_uniqueness_in_order

  # Automatically set price from product if not provided
  before_validation :set_price_from_product, on: :create

  # Update order total when order item changes
  after_save :update_order_total
  after_destroy :update_order_total

  # Allowlist for Active Admin
  def self.ransackable_attributes(auth_object = nil)
    [ "id", "quantity", "price", "order_id", "product_id", "created_at", "updated_at" ]
  end

  def self.ransackable_associations(auth_object = nil)
    [ "order", "product" ]
  end

  # Instance method - calculate subtotal
  def subtotal
    quantity * price
  end

  private

  def set_price_from_product
    self.price ||= product.price if product
  end

  def update_order_total
    order.calculate_total if order
  end

  # ✅ ADD THIS METHOD - Custom validation that works with nested attributes
  def product_uniqueness_in_order
    return unless order && product_id

    # Check if product already exists in this order's items
    duplicate = order.order_items.any? do |item|
      item.product_id == product_id && item.id != id
    end

    errors.add(:product_id, "already added to this order") if duplicate
  end
end
