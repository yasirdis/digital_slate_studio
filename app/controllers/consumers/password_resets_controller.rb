module Consumers
  class PasswordResetsController < BaseController
    rate_limit to: 5, within: 15.minutes, only: %i[create update], with: -> {
      redirect_to new_password_reset_path, alert: "Too many password reset requests. Please try again later."
    }

    def new
    end

    def create
      email = params[:email].to_s.strip.downcase
      user = User.not_archived.find_by(email: email)

      if user
        raw_token = user.generate_password_reset_token!
        PasswordResetMailer.reset_instructions(user, raw_token).deliver_later
      end

      # Always return a generic message to prevent account enumeration.
      redirect_to login_path, notice: "If an account exists for that email, a password reset link has been sent."
    end

    def edit
      @token = params[:token].to_s
      @user = User.find_by_password_reset_token(@token)
      return if @user

      redirect_to new_password_reset_path, alert: "That password reset link is invalid or has expired."
    end

    def update
      @token = params[:token].to_s
      @user = User.find_by_password_reset_token(@token)

      unless @user
        redirect_to new_password_reset_path, alert: "That password reset link is invalid or has expired."
        return
      end

      if @user.update(password_reset_params)
        @user.clear_password_reset_token!
        reset_session
        redirect_to login_path, notice: "Password updated successfully. Please log in with your new password."
      else
        flash.now[:alert] = @user.errors.full_messages.to_sentence
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def password_reset_params
      params.require(:user).permit(:password, :password_confirmation)
    end
  end
end
