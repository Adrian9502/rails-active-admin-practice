class Product < ApplicationRecord
  # Validations
  validates :name, presence: true
  validates :sku, presence: true, uniqueness: true
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :stock, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :status, inclusion: { in: %w[active archived] }

  # Associations
  has_many :order_items, dependent: :restrict_with_error
  has_many :orders, through: :order_items

  # Scopes
  scope :active, -> { where(status: "active") }
  scope :archived, -> { where(status: "archived") }
  scope :low_stock, -> { where("stock < ?", 10) }

  # Allowlist for Active Admin
  def self.ransackable_attributes(auth_object = nil)
    [ "id", "name", "sku", "price", "stock", "status", "created_at", "updated_at" ]
  end

  def self.ransackable_associations(auth_object = nil)
    [ "order_items", "orders" ]
  end

  # Instance methods
  def low_stock?
    stock < 10
  end
end
