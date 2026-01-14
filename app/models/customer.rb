class Customer < ApplicationRecord
  # Validations
  validates :full_name, presence: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :phone, presence: true

  # Associations - we'll connect this to orders later
  has_many :orders, dependent: :destroy

  # Instance method - calculates total spent
  def total_spent
    orders.sum(:total_amount)
  end

  # Allowlist attributes that can be searched in Active Admin filters
  def self.ransackable_attributes(auth_object = nil)
    # Include all attributes you want searchable in filters
    [ "id", "full_name", "email", "phone", "created_at", "updated_at" ]
  end

  # Instance method - counts completed orders
  def completed_orders_count
    orders.where(status: [ "paid", "shipped" ]).count
  end
end


# Understanding the code:
# has_many :orders means one customer can have multiple orders
# dependent: :destroy means if you delete a customer, their orders also get deleted
# total_spent is a method you can call: customer.total_spent
# URI::MailTo::EMAIL_REGEXP validates email format
