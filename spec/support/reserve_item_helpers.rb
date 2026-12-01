# frozen_string_literal: true

module ReserveItemHelpers
  # Adds a SearchWorks item to the reserve form and waits for the asynchronous
  # response to render it, so the next step doesn't race the request.
  def add_searchworks_item(ckey)
    page.find_by_id('sw_url').set(ckey)
    click_link 'add'
    within('#item_list') do
      expect(page).to have_link(href: "https://searchworks.stanford.edu/view/#{ckey}")
    end
  end

  # Submits the form with "Save and SEND request" and waits for the response page
  # to replace the current one. "Request sent" alone isn't enough to wait on,
  # since it is already shown on the edit page of a previously sent reserve.
  def save_and_send_request
    page.execute_script("document.body.dataset.beforeSubmit = 'true'")
    click_button 'Save and SEND request'
    expect(page).to have_no_css('body[data-before-submit]')
    expect(page).to have_text 'Request sent'
  end
end

RSpec.configure do |config|
  config.include ReserveItemHelpers, type: :feature
end
