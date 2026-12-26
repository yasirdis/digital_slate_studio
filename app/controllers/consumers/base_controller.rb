module Consumers
  class BaseController < ApplicationController
    # Shared base controller for all customer-facing DigitalSlate modules.
    # Keeps consumer auth, redirects, and role boundaries cleanly isolated
    # from future Admin, Support, or Webhook namespaces.
  end
end
