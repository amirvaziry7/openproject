# frozen_string_literal: true

# -- copyright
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
# ++

module Homescreen
  module Blocks
    class Welcome < Grids::WidgetComponent
      include OpenProject::TextFormatting
      include HomescreenHelper

      def title
        if default_titles.include?(Setting.welcome_title)
          localized_welcome.lookup("title")
        else
          Setting.welcome_title.presence || organization_name
        end
      end

      def text
        if default_texts.include?(Setting.welcome_text.to_s.strip)
          localized_welcome.lookup("text")
        else
          Setting.welcome_text
        end
      end

      private

      def seeded_welcome(locale)
        @seeded_welcome ||= {}
        @seeded_welcome[locale] ||= Source::SeedDataLoader.new(locale:, only: "welcome").seed_data.lookup("welcome")
      end

      def localized_welcome
        seeded_welcome(I18n.locale)
      end

      def default_titles
        %i[en fa].map { |locale| seeded_welcome(locale).lookup("title") } + ["Welcome to OpenProject!"]
      end

      def default_texts
        texts = %i[en fa].map { |locale| seeded_welcome(locale).lookup("text").strip }
        texts + [texts.first.gsub(OpenProject::Info.app_name, "OpenProject")]
      end
    end
  end
end
