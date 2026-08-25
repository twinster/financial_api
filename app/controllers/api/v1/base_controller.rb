module Api
  module V1
    class BaseController < ApplicationController
      include Authenticatable

      rescue_from ActiveRecord::RecordNotFound,  with: ->(_e) { render_error("Resource not found", :not_found) }
      rescue_from ActiveRecord::RecordInvalid,   with: ->(e)  { render_error(e.record.errors.full_messages.join(", "), :unprocessable_entity) }
      rescue_from ActiveRecord::RecordNotUnique, with: ->(_e) { render_error("Resource already exists", :unprocessable_entity) }
      rescue_from ActiveModel::RangeError,       with: ->(_e) { render_error("amount_cents is out of range", :unprocessable_entity) }
      rescue_from InsufficientFundsError,        with: ->(e)  { render_error(e.message, :unprocessable_entity) }
      rescue_from ActionController::ParameterMissing, with: ->(e) { render_error(e.message, :bad_request) }

      private

      def render_error(message, status)
        render json: { error: message }, status: status
      end
    end
  end
end
