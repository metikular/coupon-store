# frozen_string_literal: true

RSpec.describe "destroy coupons" do
  let(:user) { create(:user) }
  let!(:coupon) { create(:coupon, user:) }

  before do
    login_as user
  end

  it "deletes a coupon" do
    visit coupon_path(coupon, locale: :en)

    expect(page).to have_content coupon.store

    expect do
      click_on I18n.t("coupons.show.delete")
    end.to change(Coupon, :count).by(-1)

    expect(page).to have_current_path coupons_path(locale: :en)
    expect { coupon.reload }.to raise_error(ActiveRecord::RecordNotFound)
  end

  # The delete link uses `data-method` and `data-confirm`, which are handled by
  # rails-ujs in the browser.
  context "with JavaScript", :js do
    it "asks for confirmation and deletes the coupon" do
      visit coupon_path(coupon, locale: :en)

      accept_confirm(I18n.t("coupons.show.delete_confirmation")) do
        click_on I18n.t("coupons.show.delete")
      end

      expect(page).to have_current_path coupons_path(locale: :en)
      expect(Coupon.exists?(coupon.id)).to be false
    end

    it "keeps the coupon when the confirmation is dismissed" do
      visit coupon_path(coupon, locale: :en)

      dismiss_confirm(I18n.t("coupons.show.delete_confirmation")) do
        click_on I18n.t("coupons.show.delete")
      end

      expect(page).to have_current_path coupon_path(coupon, locale: :en)
      expect(Coupon.exists?(coupon.id)).to be true
    end
  end
end
