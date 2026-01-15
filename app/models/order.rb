class Order < ApplicationRecord
  # Associations
  belongs_to :customer
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items

  # Accept nested attributes for order items
  accepts_nested_attributes_for :order_items, allow_destroy: true

  # Validations
  validates :order_number, presence: true, uniqueness: true
  validates :status, inclusion: { in: %w[pending paid shipped cancelled] }

  # ❌ OLD (causes the error):
  # validates :total_amount, numericality: { greater_than_or_equal_to: 0 }

  # ✅ NEW (allows nil on creation):
  validates :total_amount, numericality: { greater_than_or_equal_to: 0, allow_nil: true }

  # Scopes for filtering
  scope :pending, -> { where(status: "pending") }
  scope :paid, -> { where(status: "paid") }
  scope :shipped, -> { where(status: "shipped") }
  scope :cancelled, -> { where(status: "cancelled") }

  # Auto-generate order number before creating
  before_validation :generate_order_number, on: :create

  # Set default total_amount before validation
  before_validation :set_default_total, on: :create

  # Allowlist attributes for Active Admin filters
  def self.ransackable_attributes(auth_object = nil)
    [ "id", "order_number", "status", "total_amount", "customer_id", "created_at", "updated_at" ]
  end

  # Allowlist associations for Active Admin
  def self.ransackable_associations(auth_object = nil)
    [ "customer", "order_items", "products" ]
  end

  # Calculate total from order items
  def calculate_total
    new_total = order_items.sum { |item| item.quantity * item.price }
    update_column(:total_amount, new_total) unless total_amount == new_total
  end

  private

  def generate_order_number
    return if order_number.present?

    # Generate format: ORD-YYYYMMDD-XXXX
    date_part = Time.current.strftime("%Y%m%d")
    random_part = SecureRandom.hex(2).upcase
    self.order_number = "ORD-#{date_part}-#{random_part}"
  end

  # Set default total_amount to 0 if nil
  def set_default_total
    self.total_amount ||= 0
  end
end
