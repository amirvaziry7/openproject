# frozen_string_literal: true

#-- copyright
# OpenProject is an open source project management software.
# Copyright (C) the OpenProject GmbH
#
# This program is free software; you can redistribute it and/or
# modify it under the terms of the GNU General Public License version 3.
#
# OpenProject is a fork of ChiliProject, which is a fork of Redmine. The copyright follows:
# Copyright (C) 2006-2013 Jean-Philippe Lang
# Copyright (C) 2010-2013 the ChiliProject Team
#
# This program is free software; you can redistribute it and/or
# modify it under the terms of the GNU General Public License
# as published by the Free Software Foundation; either version 2
# of the License, or (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program; if not, write to the Free Software
# Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301, USA.
#
# See COPYRIGHT and LICENSE files for more details.
#++

require "spec_helper"

RSpec.describe "Localization", with_settings: { login_required?: false,
                                                available_languages: %w[de en],
                                                default_language: "en" } do
  context "with a HTTP header Accept-Language having a valid supported language" do
    before do
      Capybara.current_session.driver.header("Accept-Language", "de,de-de;q=0.8,en-us;q=0.5,en;q=0.3")
    end

    it "uses the configured default instead of the browser language" do
      visit projects_path

      expect(page)
        .to have_text("Projects")
    end
  end

  context "with a HTTP header Accept-Language having an unsupported language" do
    before do
      Capybara.current_session.driver.header("Accept-Language", "zz")
    end

    it "uses the default language configured in administration" do
      visit projects_path

      expect(page).to have_text("Projects")
    end
  end

  context "with Persian as the instance language",
          with_settings: { available_languages: %w[en fa], default_language: "fa" } do
    before do
      Capybara.current_session.driver.header("Accept-Language", "en-US,en;q=0.9")
    end

    it "renders the project page in Persian with right-to-left direction" do
      visit projects_path

      expect(page).to have_text("پروژه‌ها")
      expect(page).to have_css('html[lang="fa"][dir="rtl"]', visible: :all)
    end

    it "renders the login page with right-to-left direction" do
      visit signin_path

      expect(page).to have_css('html[lang="fa"][dir="rtl"]', visible: :all)
      expect(page).to have_css('img.op-institution-logo[src*="university_logo"]')
      expect(page).to have_css('link[rel="icon"][type="image/svg+xml"][href*="icon_logo"]', visible: :all)
    end

    it "shows the Persian institutional footer in both interface languages" do
      text = "تهیه شده در مرکز علوم نوین پدافندی دانشکده و پژوهشکده پدافند غیرعامل دانشگاه جامع امام حسین (ع)"
      visit signin_path

      expect(page).to have_css('footer.op-institution-footer[lang="fa"][dir="rtl"]', exact_text: text, count: 1)

      visit signin_path(ui_language: "en")
      expect(page).to have_css('html[lang="en"]', visible: :all)
      expect(page).to have_css("footer.op-institution-footer", exact_text: text, count: 1)

      visit projects_path
      expect(page).to have_css("footer.op-institution-footer", exact_text: text, count: 1)
    end

    it "uses the full institutional application name in both interface languages" do
      title = "سامانه جامع مدیریت پروژه"

      %w[fa en].each do |language|
        visit signin_path(ui_language: language)

        expect(page).to have_title(title)
        expect(OpenProject::Info.app_name).to eq(title)
        expect(page).to have_no_text("OpenProject")
      end
    end

    it "defaults to Persian for an existing account with English saved in its profile" do
      user = create(:user, language: "en")
      login_as(user)

      visit projects_path

      expect(page).to have_text("پروژه‌ها")
      expect(page).to have_css('html[lang="fa"][dir="rtl"]', visible: :all)
      expect(user.reload.language).to eq("en")
    end

    it "keeps Persian even when the browser prefers English" do
      Capybara.current_session.driver.header("Accept-Language", "en")

      visit projects_path

      expect(page).to have_css('html[lang="fa"][dir="rtl"]', visible: :all)
    end

    context "when signing in with credentials" do
      let(:password) { "Localization-test-2026!" }
      let!(:user) do
        create(:user, language: "en", password:, password_confirmation: password,
                      first_login: false, force_password_change: false)
      end

      it "keeps Persian after login for a legacy English account" do
        login_with(user.login, password)

        expect(page).to have_current_path(home_path)
        expect(page).to have_css('html[lang="fa"][dir="rtl"]', visible: :all)
        visit projects_path
        expect(page).to have_css('html[lang="fa"][dir="rtl"]', visible: :all)
        expect(user.reload.language).to eq("en")
      end

      it "retains a manual English selection across login and logout" do
        visit signin_path(ui_language: "en")
        login_with(user.login, password, visit_signin_path: false)

        expect(page).to have_current_path(home_path)
        expect(page).to have_css('html[lang="en"][dir="ltr"]', visible: :all)
        logout
        visit signin_path
        expect(page).to have_css('html[lang="en"][dir="ltr"]', visible: :all)

        visit signin_path(ui_language: "fa")
        login_with(user.login, password, visit_signin_path: false)
        expect(page).to have_current_path(home_path)
        expect(page).to have_css('html[lang="fa"][dir="rtl"]', visible: :all)
        expect(user.reload.language).to eq("en")
      end
    end

    it "switches the login language and remembers it on subsequent pages" do
      Capybara.current_session.driver.header("Accept-Language", "en")
      visit signin_path(back_url: projects_path)

      expect(page).to have_select("ui_language", selected: "فارسی")
      expect(page).to have_no_text("<++#%>")
      select "English", from: "ui_language"
      find('.op-language-selector input[type="submit"]').click

      expect(page).to have_css('html[lang="en"][dir="ltr"]', visible: :all)
      expect(page).to have_select("ui_language", selected: "English")
      expect(page).to have_field("back_url", with: projects_path, type: :hidden)

      visit projects_path
      expect(page).to have_css('html[lang="en"][dir="ltr"]', visible: :all)

      select "فارسی", from: "ui_language"
      find('.op-language-selector input[type="submit"]').click
      expect(page).to have_css('html[lang="fa"][dir="rtl"]', visible: :all)
    end

    it "offers only Persian and English in the header",
       with_settings: { available_languages: %w[de en fa] } do
      visit signin_path

      expect(page).to have_select("ui_language", options: ["English", "فارسی"])
    end

    it "ignores unsupported or malformed language selections" do
      Capybara.current_session.driver.header("Accept-Language", "en")

      visit signin_path(ui_language: "zz")
      expect(page).to have_css('html[lang="fa"][dir="rtl"]', visible: :all)

      visit signin_path(ui_language: ["fa"])
      expect(page).to have_css('html[lang="fa"][dir="rtl"]', visible: :all)
    end

    it "switches an authenticated session without changing the account preference" do
      user = create(:user, language: "en")
      login_as(user)

      visit projects_path(ui_language: "fa")
      expect(page).to have_css('html[lang="fa"][dir="rtl"]', visible: :all)
      expect(user.reload.language).to eq("en")

      visit projects_path
      expect(page).to have_css('html[lang="fa"][dir="rtl"]', visible: :all)
    end
  end
end
