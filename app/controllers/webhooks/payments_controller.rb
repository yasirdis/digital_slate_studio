module Webhooks
  class PaymentsController < ApplicationController
    # External payment gateway webhooks do not send Rails CSRF tokens.
    # Authenticity is strictly enforced via HMAC-SHA256 signature verification.
    skip_forgery_protection

    def create
      payload = request.raw_post
      signature = request.headers["X-Razorpay-Signature"].presence || request.headers["X-Signature"].presence
      secret = webhook_secret

      unless Payment.valid_webhook_signature?(payload: payload, signature: signature, secret: secret)
        render json: { error: "Invalid webhook signature" }, status: :unauthorized
        return
      end

      event = JSON.parse(payload)
      order_id = event["order_id"].to_s
      payment_id = event["payment_id"].to_s
      amount_paise = event["amount_paise"]

      payment = Payment.find_by(gateway_order_id: order_id)
      unless payment
        render json: { error: "Order not found" }, status: :not_found
        return
      end

      if amount_paise.present? && amount_paise.to_i != payment.amount_paise
        render json: { error: "Amount mismatch" }, status: :unprocessable_entity
        return
      end

      case event["event"].to_s
      when "payment.captured", "payment.paid"
        payment.mark_paid!(gateway_payment_id: payment_id)
        render json: { status: "ok", payment_status: payment.reload.status }, status: :ok
      when "payment.failed"
        payment.update!(status: :failed) unless payment.paid?
        render json: { status: "ok", payment_status: payment.reload.status }, status: :ok
      else
        render json: { status: "ignored" }, status: :ok
      end
    rescue JSON::ParserError
      render json: { error: "Invalid JSON payload" }, status: :bad_request
    end

    private

    def webhook_secret
      ENV["PAYMENT_WEBHOOK_SECRET"].presence || Rails.application.credentials.dig(:payments, :webhook_secret)
    end
  end
end
