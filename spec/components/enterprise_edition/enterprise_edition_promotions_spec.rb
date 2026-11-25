# frozen_string_literal: true

# -- copyright
# OpenProject is an open source project management software.
# Copyright (C) 2010-2024 the OpenProject GmbH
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
# ++

require "rails_helper"

RSpec.describe EnterpriseEdition, "promotion visibility", type: :component, with_config: { ee_hide_banners: true } do
  it "hides promotions by default" do
    expect(Settings::Definition[:ee_hide_banners].default).to be(true)
  end

  [EnterpriseEdition::UpsellButtonsComponent,
   EnterpriseEdition::BuyNowButtonComponent,
   EnterpriseEdition::TrialTeaserComponent,
   EnterpriseTrials::BannerComponent,
   EnterpriseTrials::TrialButtonComponent].each do |component_class|
    it "does not render #{component_class.name}" do
      component = if component_class == EnterpriseEdition::UpsellButtonsComponent
                    component_class.new(:baseline_comparison)
                  else
                    component_class.new
                  end

      expect(render_inline(component).to_html).to be_empty
    end
  end

  it "hides banners even when explicitly requested to always show" do
    component = EnterpriseEdition::BannerComponent.new(:baseline_comparison, show_always: true)

    expect(render_inline(component).to_html).to be_empty
  end

  context "with a trial token", :with_ee_trial, with_ee: :baseline_comparison do
    it "hides trial banners while keeping the feature available" do
      component = EnterpriseEdition::BannerComponent.new(:baseline_comparison)

      expect(render_inline(component).to_html).to be_empty
      expect(EnterpriseToken.allows_to?(:baseline_comparison)).to be(true)
    end
  end
end
