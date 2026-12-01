# Pin npm packages by running ./bin/importmap

pin "application"
pin "@rails/ujs", to: "rails-ujs.esm.js"
pin_all_from "app/javascript/reserves", under: "reserves"
