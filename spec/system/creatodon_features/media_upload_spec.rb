# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Creatodon media upload', :attachment_processing, :inline_jobs, :js, :streaming do
  include CreatodonFeatureStories

  let(:user) { create_onboarded_user(username: 'media_user') }
  let(:add_image_label) { frontend_translation('account_edit.image_edit.add_button') }

  before do
    log_in_through_ui(user)
    visit '/profile/edit'
    first(:button, add_image_label, minimum: 1)
  end

  it 'uploads a cover photo from the profile edit UI' do
    # 新しいユーザーは画像未設定なので「画像を追加」ボタン (最初がヘッダー画像)
    first(:button, add_image_label).click

    expect(page).to have_css('.dialog-modal')
    expect(page).to have_css(
      '.dialog-modal__header__title',
      text: Regexp.union(
        frontend_translation('account_edit.upload_modal.title_add.header'),
        frontend_translation('account_edit.upload_modal.title_add.avatar')
      )
    )
    expect(page).to have_button(frontend_translation('account_edit.upload_modal.step_upload.button'))

    find('.dialog-modal input[type="file"]', visible: :all).set(file_fixture('header.png'))

    within('.dialog-modal') do
      click_button frontend_translation('account_edit.upload_modal.next')
      click_button frontend_translation('account_edit.upload_modal.done')
    end

    expect(page)
      .to have_no_css('.dialog-modal')
      .and have_css('header img[src]', minimum: 1)
  end
end
