module Consumers
  class RegistrationsController < BaseController
    before_action :redirect_if_authenticated

    rate_limit to: 5, within: 10.minutes, only: :create, with: -> {
      redirect_to signup_path, alert: "Too many signup attempts. Please try again in a few minutes."
    }

    def new
      @user = User.new
    end

    def create
      @user = User.new(registration_params)
      @user.role = :customer

      if @user.save
        sign_in_user(@user)
        redirect_to dashboard_path, notice: "Free account created! Welcome, #{@user.name}."
      else
        flash.now[:alert] = @user.errors.full_messages.to_sentence
        render :new, status: :unprocessable_entity
      end
    end

    private

    def registration_params
      params.require(:user).permit(:name, :email, :phone, :password, :password_confirmation)
    end
  end
end
