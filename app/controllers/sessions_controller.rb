class SessionsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:create]

  def create
    user = User.find_by(email: permit_params[:email]&.downcase)

    if user&.authenticate(permit_params[:password])
      token = JsonWebToken.encode(user_id: user.id)
      render json: { user: user.as_json(only: [:id, :email]), token: token }
    else
      render json: { error: 'Invalid email or password' }, status: :unauthorized
    end
  end

  private

  def permit_params
    params.permit(:email, :password)
  end
end
