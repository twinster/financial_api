class Transaction < ApplicationRecord
  TYPES = %w[deposit withdrawal transfer].freeze

  belongs_to :from_user, class_name: 'User', optional: true
  belongs_to :to_user, class_name: 'User', optional: true

  validates :transaction_type, inclusion: { in: TYPES }
  validates :amount_cents, numericality: { greater_than: 0, only_integer: true }
  validate :users_present_for_type, :users_are_distinct

  private

  def users_present_for_type
    case transaction_type
    when 'deposit'    then errors.add(:to_user, 'required for deposit') if to_user.nil?
    when 'withdrawal' then errors.add(:from_user, 'required for withdrawal') if from_user.nil?
    when 'transfer'
      errors.add(:from_user, 'required for transfer') if from_user.nil?
      errors.add(:to_user, 'required for transfer') if to_user.nil?
    end
  end

  def users_are_distinct
    return if from_user_id.nil? || to_user_id.nil?

    errors.add(:to_user, 'must be different from the sender') if from_user_id == to_user_id
  end
end
