class User < ApplicationRecord
  has_secure_password

  has_many :sent_transactions, class_name: 'Transaction', foreign_key: :from_user_id, inverse_of: :from_user
  has_many :received_transactions, class_name: 'Transaction', foreign_key: :to_user_id, inverse_of: :to_user

  validates :email, presence: true, uniqueness: { case_sensitive: false },
            format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :balance_cents, numericality: { greater_than_or_equal_to: 0, only_integer: true }

  before_validation { email&.downcase! }
end
