class User < ApplicationRecord
  has_secure_password

  has_many :sent_transactions, class_name: "Transaction", foreign_key: :from_user_id, inverse_of: :from_user
  has_many :received_transactions, class_name: "Transaction", foreign_key: :to_user_id, inverse_of: :to_user

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :email, presence: true, uniqueness: true,
            format: { with: URI::MailTo::EMAIL_REGEXP }
end
