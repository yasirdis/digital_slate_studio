class PasswordResetMailer < ApplicationMailer
  def reset_instructions(user, raw_token)
    @user = user
    @reset_url = edit_password_reset_url(token: raw_token)
    mail(to: @user.email, subject: "Reset your DigitalSlate password")
  end
end
