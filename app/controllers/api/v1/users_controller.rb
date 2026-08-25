module Api
  module V1
    class UsersController < BaseController
      skip_before_action :authenticate_user!, only: :create

      def create
        user = User.create!(user_params)
        token = JsonWebToken.encode(user_id: user.id)
        render json: render_user(user).merge(token: token), status: :created
      end

      def show
        user = User.find(params[:id])
        return render_error("You are not allowed to view this user", :forbidden) unless user == current_user

        render json: user, serializer: UserWithBalanceSerializer, status: :ok
      end

      private

      def render_user(user)
        UserWithBalanceSerializer.new(user).as_json
      end

      def user_params
        params.permit(:email, :password)
      end
    end
  end
end
