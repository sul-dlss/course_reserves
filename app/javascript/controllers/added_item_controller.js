import { Controller } from "@hotwired/stimulus"
import { togglePartialWorkTextarea, show_changed, check_validations, check_loan_period, clean_up_loading } from "reserves/form"

// Attached to an item inserted by reserves/add_item.turbo_stream.erb:
// wires up the new item and resets the "add" controls.
export default class extends Controller {
  connect() {
    togglePartialWorkTextarea()
    show_changed($("#item_list"))
    check_validations()
    check_loan_period()
    $("#sw_url").val("")
    clean_up_loading()
  }
}
