// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import { Turbo } from "@hotwired/turbo-rails"
import "reserves/nojs"
import "reserves/modal"
import "reserves/form"
import "controllers"

// Only use Turbo where it's opted in with data-turbo="true" (e.g. adding items with Turbo Streams)
Turbo.session.drive = false
