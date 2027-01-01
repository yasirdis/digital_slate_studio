Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  scope module: :consumers do
    root "pages#home"
    get "privacy", to: "pages#privacy", as: :privacy
    get "terms", to: "pages#terms", as: :terms
    get "careers", to: "pages#careers", as: :careers
    resources :enquiries, only: %i[create]

    # Authentication
    get "signup", to: "registrations#new", as: :signup
    post "signup", to: "registrations#create"
    get "login", to: "sessions#new", as: :login
    post "login", to: "sessions#create"
    delete "logout", to: "sessions#destroy", as: :logout

    # Password reset (expiring random tokens)
    get "password/reset", to: "password_resets#new", as: :new_password_reset
    post "password/reset", to: "password_resets#create", as: :password_resets
    get "password/reset/edit", to: "password_resets#edit", as: :edit_password_reset
    patch "password/reset", to: "password_resets#update", as: :update_password_reset

    # Authenticated user workspace
    get "dashboard", to: "dashboard#show", as: :dashboard
    get "settings", to: "settings#show", as: :settings
    patch "settings/profile", to: "settings#update_profile", as: :settings_profile
    patch "settings/password", to: "settings#update_password", as: :settings_password

    # Public dedicated product detail pages (/products/:slug)
    resources :products, only: %i[show], param: :slug, constraints: { slug: /[a-z0-9-]+/ }

    # Public browsable theme gallery (105+ visiting card themes)
    get "themes", to: "visiting_cards#themes", as: :themes

    # #01 Motion-Graphics Digital Visiting Card Studio & Dedicated Dashboard
    resources :visiting_cards, except: %i[show] do
      collection do
        get :themes
      end
      member do
        get :preview
        get :vcard
        patch :apply_theme
        delete :remove_logo
        delete :remove_profile_picture
        delete "social_links/:link_id/icon", action: :remove_social_link_icon, as: :remove_social_link_icon
        get :renew
        post :checkout
      end
    end

    # Digital Product & Service Catalog Studio & Management Dashboard
    resources :catalogs do
      collection do
        get :themes
      end
      member do
        get :preview
        get :qr_code
        get :plan
        post :checkout
        patch :apply_theme
        delete :remove_logo
        delete :remove_banner
        delete :remove_background_image
        delete "gallery_images/:attachment_id", action: :remove_gallery_image, as: :remove_gallery_image
      end
      resources :products, controller: "catalog_products", except: %i[index show] do
        member do
          get :qr_code
          patch :move
          delete "images/:attachment_id", action: :remove_image, as: :remove_image
        end
      end
      resources :services, controller: "catalog_services", except: %i[index show] do
        member do
          get :qr_code
          patch :move
          delete "images/:attachment_id", action: :remove_image, as: :remove_image
        end
      end
    end

    # Isolated public tool routes
    # Visiting Cards: /c/:slug
    # Digital Product & Service Catalogs: /catalog/:slug
    # Future QR Menus: /m/:slug
    # Future Event Invites: /e/:slug
    get "c/:slug", to: "public_cards#show", as: :public_card, constraints: { slug: /[a-z0-9-]+/ }
    get "c/:slug/contact.vcf", to: "public_cards#vcard", as: :public_card_vcard, constraints: { slug: /[a-z0-9-]+/ }

    get "catalog/:slug", to: "public_catalogs#show", as: :public_catalog, constraints: { slug: /[a-z0-9-]+/ }
    get "catalog/:slug/qr", to: "public_catalogs#qr_code", as: :public_catalog_qr, constraints: { slug: /[a-z0-9-]+/ }
    get "catalog/:slug/products/:item_slug", to: "public_catalogs#product", as: :public_catalog_product, constraints: { slug: /[a-z0-9-]+/, item_slug: /[a-z0-9-]+/ }
    get "catalog/:slug/products/:item_slug/qr", to: "public_catalogs#product_qr", as: :public_catalog_product_qr, constraints: { slug: /[a-z0-9-]+/, item_slug: /[a-z0-9-]+/ }
    get "catalog/:slug/services/:item_slug", to: "public_catalogs#service", as: :public_catalog_service, constraints: { slug: /[a-z0-9-]+/, item_slug: /[a-z0-9-]+/ }
    get "catalog/:slug/services/:item_slug/qr", to: "public_catalogs#service_qr", as: :public_catalog_service_qr, constraints: { slug: /[a-z0-9-]+/, item_slug: /[a-z0-9-]+/ }
  end

  # HMAC-verified payment gateway webhook
  namespace :webhooks do
    post "payments", to: "payments#create"
  end
end
