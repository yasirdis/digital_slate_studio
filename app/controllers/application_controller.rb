class ApplicationController < ActionController::Base
  allow_browser versions: :modern
  stale_when_importmap_changes

  protect_from_forgery with: :exception

  helper_method :current_user, :logged_in?

  private

  def current_user
    return @current_user if defined?(@current_user)

    @current_user = session[:user_id].present? ? User.not_archived.find_by(id: session[:user_id]) : nil
  end

  def logged_in?
    current_user.present?
  end

  def require_authentication!
    return if logged_in?

    store_return_to if request.request_method == "GET"
    redirect_to login_path, alert: "Please log in to continue."
  end

  def redirect_if_authenticated
    redirect_to dashboard_path if logged_in?
  end

  def require_role!(*roles)
    return if logged_in? && roles.any? { |role| current_user.public_send("#{role}?") }

    render plain: "Forbidden", status: :forbidden
  end

  def sign_in_user(user)
    reset_session
    session[:user_id] = user.id
    @current_user = user
  end

  def sign_out_user
    reset_session
    @current_user = nil
  end

  def store_return_to
    return unless request.fullpath.start_with?("/") && !request.fullpath.start_with?("//")

    session[:return_to] = request.fullpath
  end

  def safe_redirect_after_auth(default_path = dashboard_path)
    target = session.delete(:return_to)
    if target.is_a?(String) && target.start_with?("/") && !target.start_with?("//")
      target
    else
      default_path
    end
  end
end
