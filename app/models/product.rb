class Product < ApplicationRecord
  # Validations - ensures data quality
  validates :name, presence: true
  validates :sku, presence: true, uniqueness: true
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :stock, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :status, inclusion: { in: %w[active archived] }

  # Associations - we'll add this later when we create OrderItem
  # has_many :order_items

  # Scopes - shortcuts for common queries
  scope :active, -> { where(status: "active") }
  scope :archived, -> { where(status: "archived") }
  scope :low_stock, -> { where("stock < ?", 10) }

  # Allowlist attributes for searching/filtering in Active Admin
  def self.ransackable_attributes(auth_object = nil)
    %w[id name sku price stock status created_at updated_at]
  end

  # Allowlist associations (even if empty)
  def self.ransackable_associations(auth_object = nil)
    []
  end


  # Instance methods
  def low_stock?
    stock < 10
  end
end


# validates ensures data is correct before saving
# scope creates reusable queries like Product.active
# low_stock? is a method you can call on any product: product.low_stock?
