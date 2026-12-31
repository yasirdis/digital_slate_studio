# Pin npm packages by running ./bin/importmap

pin "application"
pin "theme_library"
pin "social_and_details"
pin "image_adjuster"
pin "landing_motion"
pin "vc_cinema"
pin "royal_king_reveal"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"
