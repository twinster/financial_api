class TransferService
  def initialize(from_user:, to_user:, amount_cents:)
    @from_user = from_user
    @to_user = to_user
    @amount_cents = amount_cents
  end

  def call
    ActiveRecord::Base.transaction do
      # lock in a fixed order (by id) so two reverse-direction transfers
      # between the same pair of accounts can't deadlock each other
      [from_user, to_user].sort_by(&:id).each(&:lock!)

      transaction = Transaction.create!(from_user: from_user, to_user: to_user,
                                        transaction_type: 'transfer', amount_cents: amount_cents)
      raise InsufficientFundsError if from_user.balance_cents < transaction.amount_cents

      from_user.decrement!(:balance_cents, transaction.amount_cents)
      to_user.increment!(:balance_cents, transaction.amount_cents)
      transaction
    end
  end

  private

  attr_reader :from_user, :to_user, :amount_cents
end
