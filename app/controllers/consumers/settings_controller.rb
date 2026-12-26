module Consumers
  class SettingsController < BaseController
    before_action :require_authentication!

    def show
      @user = current_user
      @payments = current_user.payments.not_archived.includes(:payable).recent_first
    end

    def update_profile
      @user = current_user
      @payments = current_user.payments.not_archived.includes(:payable).recent_first

      if @user.update(profile_params)
        redirect_to settings_path, notice: "Profile & contact info saved."
      else
        flash.now[:alert] = @user.errors.full_messages.to_sentence
        render :show, status: :unprocessable_entity
      end
    end

    def update_password
      @user = current_user
      @payments = current_user.payments.not_archived.includes(:payable).recent_first

      unless @user.authenticate(params[:current_password].to_s)
        flash.now[:alert] = "Current password is incorrect."
        render :show, status: :unprocessable_entity
        return
      end

      if params[:user].blank? || params[:user][:password].blank?
        flash.now[:alert] = "New password cannot be blank."
        render :show, status: :unprocessable_entity
        return
      end

      if @user.update(password_params)
        # Preserve authenticated session cleanly while rotating session ID.
        sign_in_user(@user)
        redirect_to settings_path, notice: "Password updated successfully."
      else
        flash.now[:alert] = @user.errors.full_messages.to_sentence
        render :show, status: :unprocessable_entity
      end
    end

    private

    def profile_params
      params.require(:user).permit(:name, :email, :phone)
    end

    def password_params
      params.require(:user).permit(:password, :password_confirmation)
    end
  end
end
