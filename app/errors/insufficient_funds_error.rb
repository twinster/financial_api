class InsufficientFundsError < StandardError
  def initialize(msg = 'Insufficient funds')
    super
  end
end
