# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Creating Reserves', :js do
  before do
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(
      CurrentUser.new('123', Settings.workgroups.superuser)
    )

    allow(SearchWorksItem).to receive(:new).with('12345').and_return(
      instance_double(SearchWorksItem, valid?: true, to_h: { ckey: '12345', title: 'Cats!' })
    )

    allow(SearchWorksItem).to receive(:new).with('54321').and_return(
      instance_double(SearchWorksItem, valid?: true, to_h: { ckey: '54321', title: 'Dogs!' })
    )
  end

  describe 'Save and Send Buttons' do
    it 'has the Send button disabled and enables when an item is added (disabled when removed)' do
      visit new_reserve_path(comp_key: 'AA-272C,123,456')

      expect(page).to have_button('Save draft', disabled: false)
      expect(page).to have_button('Save and SEND request', disabled: true)

      add_searchworks_item('12345')

      expect(page).to have_button('Save draft', disabled: false)
      expect(page).to have_button('Save and SEND request', disabled: false)

      within(first('.reserve')) do
        click_link '[delete]'
      end

      expect(page).to have_button('Save draft', disabled: false)
      expect(page).to have_button('Save and SEND request', disabled: true)
    end

    it 'persists items' do
      visit new_reserve_path(comp_key: 'AA-272C,123,456')

      add_searchworks_item('12345')
      add_searchworks_item('54321')

      save_and_send_request

      ckeys = Reserve.last.item_list.pluck('ckey')
      expect(ckeys).to eq(%w[12345 54321])
    end
  end

  describe 'Adding/Removing Items' do
    it 'allows items to be added and removed' do
      visit new_reserve_path(comp_key: 'AA-272C,123,456')

      add_searchworks_item('12345')
      add_searchworks_item('54321')

      within('#item_list') do
        expect(page).to have_css('.reserve:not(#add_row)', count: 2)

        expect(page).to have_link('Cats!', href: 'https://searchworks.stanford.edu/view/12345')
        expect(page).to have_link('Dogs!', href: 'https://searchworks.stanford.edu/view/54321')

        within(first('.reserve')) do
          click_link '[delete]'
        end

        expect(page).to have_css('.reserve:not(#add_row)', count: 1)
        expect(page).to have_no_link('Cats!')
        expect(page).to have_link('Dogs!', href: 'https://searchworks.stanford.edu/view/54321')
      end
    end

    it 'alerts when the item is not found in SearchWorks' do
      allow(SearchWorksItem).to receive(:new).with('99999').and_return(
        instance_double(SearchWorksItem, valid?: false)
      )
      visit new_reserve_path(comp_key: 'AA-272C,123,456')

      page.find_by_id('sw_url').set('99999')
      accept_alert('This does not appear to be a valid item in SearchWorks') do
        click_link 'add'
      end

      expect(page).to have_no_css('#item_list .reserve:not(#add_row)')
    end

    it 'does not allow the same item to be added twice' do
      visit new_reserve_path(comp_key: 'AA-272C,123,456')

      add_searchworks_item('12345')

      within('#item_list') do
        expect(page).to have_css('.reserve:not(#add_row)', count: 1)
        expect(page).to have_link(href: 'https://searchworks.stanford.edu/view/12345', count: 1)
      end

      page.find_by_id('sw_url').set('12345')
      click_link 'add'

      within('#item_list') do
        expect(page).to have_css('.reserve:not(#add_row)', count: 1)
        expect(page).to have_link(href: 'https://searchworks.stanford.edu/view/12345', count: 1)
      end
    end
  end
end
