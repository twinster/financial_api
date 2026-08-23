class UsersController < ApplicationController
  skip_before_action :authenticate_user!, only: :create

  def create
    user = User.create!(user_params)
    token = JsonWebToken.encode(user_id: user.id)
    render json: render_user(user).merge(token: token), status: :created
  end

  def show
    user = User.find(params[:id])
    return render_error('You are not allowed to view this user', :forbidden) unless user == current_user

    render json: render_user(user), status: :ok
  end

  private

  def render_user(user)
    user.as_json(only: [:id, :email, :balance_cents])
  end

  def user_params
    params.permit(:email, :password)
  end
end
