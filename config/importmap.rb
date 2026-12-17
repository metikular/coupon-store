# Pin npm packages by running ./bin/importmap

pin "application", preload: true
pin "@rails/ujs", to: "@rails--ujs.js" # @7.0.3
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "stimulus.min.js", preload: true
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js", preload: true
pin "@ericblade/quagga2", to: "@ericblade--quagga2.js" # @1.8.4
pin_all_from "app/javascript/controllers", under: "controllers"
pin_all_from "app/javascript/utils", under: "utils"
