module Consumers
  class SessionsController < BaseController
    before_action :redirect_if_authenticated, only: %i[new create]

    rate_limit to: 10, within: 1.minute, only: :create, with: -> {
      redirect_to login_path, alert: "Too many login attempts. Please wait a minute and try again."
    }

    def new
    end

    def create
      identifier = params[:identifier].to_s.strip
      password = params[:password].to_s

      user = User.find_by_identifier(identifier)

      if user&.authenticate(password)
        sign_in_user(user)
        redirect_to safe_redirect_after_auth(dashboard_path), notice: "Logged in to Dashboard."
      else
        flash.now[:alert] = "Invalid email/mobile number or password."
        render :new, status: :unprocessable_entity
      end
    end

    def destroy
      sign_out_user
      redirect_to login_path, notice: "Logged out successfully."
    end
  end
end
