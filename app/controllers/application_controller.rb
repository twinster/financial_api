class ApplicationController < ActionController::API
  include Authenticatable

  rescue_from ActiveRecord::RecordNotFound,  with: -> (e) { render_error(e.message, :not_found) }
  rescue_from ActiveRecord::RecordInvalid,   with: -> (e) { render_error(e.record.errors.full_messages.join(', '), :unprocessable_entity) }
  rescue_from ActiveRecord::RecordNotUnique, with: ->(_e) { render_error('Resource already exists', :unprocessable_entity) }
  rescue_from ActiveModel::RangeError,       with: ->(_e) { render_error('amount_cents is out of range', :unprocessable_entity) }
  rescue_from InsufficientFundsError,        with: -> (e) { render_error(e.message, :unprocessable_entity) }
  rescue_from ActionController::ParameterMissing, with: -> (e) { render_error(e.message, :bad_request) }

  private

  def render_error(message, status)
    render json: { error: message }, status: status
  end

  def render_transaction(transaction, status: :created)
    render json: transaction.as_json(only: [:id, :transaction_type, :amount_cents, :from_user_id, :to_user_id, :created_at]),
           status: status
  end
end
