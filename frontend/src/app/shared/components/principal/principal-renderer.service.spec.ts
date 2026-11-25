//-- copyright
// OpenProject is an open source project management software.
// Copyright (C) the OpenProject GmbH
//
// This program is free software; you can redistribute it and/or
// modify it under the terms of the GNU General Public License version 3.
//
// OpenProject is a fork of ChiliProject, which is a fork of Redmine. The copyright follows:
// Copyright (C) 2006-2013 Jean-Philippe Lang
// Copyright (C) 2010-2013 the ChiliProject Team
//
// This program is free software; you can redistribute it and/or
// modify it under the terms of the GNU General Public License
// as published by the Free Software Foundation; either version 2
// of the License, or (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program. If not, see <https://www.gnu.org/licenses/>.
//
// See COPYRIGHT and LICENSE files for more details.
//++

import { TestBed } from '@angular/core/testing';
import { PathHelperService } from 'core-app/core/path-helper/path-helper.service';
import { ApiV3Service } from 'core-app/core/apiv3/api-v3.service';
import { ColorsService } from 'core-app/shared/components/colors/colors.service';
import { PrincipalRendererService } from './principal-renderer.service';
import { imagePath } from 'core-app/shared/helpers/images/path-helper';

describe('PrincipalRendererService', () => {
  let service:PrincipalRendererService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [
        PrincipalRendererService,
        ColorsService,
        { provide: PathHelperService, useValue: {} },
        { provide: ApiV3Service, useValue: { users: { id: () => ({ avatar: '/missing-user-avatar' }) } } },
      ],
    });

    service = TestBed.inject(PrincipalRendererService);
  });

  describe('default user image', () => {
    afterEach(() => vi.restoreAllMocks());

    const renderUser = (name:string, hideName = true, imageAltText?:string) => {
      const container = document.createElement('div');
      service.render(
        container,
        { id: '1', name, href: '/api/v3/users/1' },
        { hide: hideName, link: false },
        { hide: false, size: 'default', imageAltText },
        { isActivated: false },
      );
      return container;
    };

    it.each(['Amir Vaziry', 'امیر وزیری', 'Madonna'])('shows the PNG instead of initials for %s', (name) => {
      const container = renderUser(name);
      const image = container.querySelector('img');

      expect(image).toHaveAttribute('src', imagePath('default-user-avatar.png'));
      expect(image).toHaveAccessibleName(name);
      expect(container.textContent).toBe('');
      expect(image).toHaveAttribute('draggable', 'false');
    });

    it('uses the requested accessible image description', () => {
      expect(renderUser('Amir Vaziry', true, 'Profile picture').querySelector('img'))
        .toHaveAccessibleName('Profile picture');
    });

    it('hides the image from assistive technology when the name is visible', () => {
      const container = renderUser('Amir Vaziry', false);

      expect(container.querySelector('img')).toHaveAttribute('aria-hidden', 'true');
      expect(container.querySelector('img')).toHaveAttribute('alt', '');
      expect(container).toHaveTextContent('Amir Vaziry');
    });

    it('keeps the default image if the personal avatar fails to load', () => {
      const personalImage = new Image();
      vi.spyOn(globalThis, 'Image').mockImplementation(function () { return personalImage; });

      const container = renderUser('Amir Vaziry');
      personalImage.dispatchEvent(new Event('error'));

      expect(container.querySelector('img')).toHaveAttribute('src', imagePath('default-user-avatar.png'));
    });

    it('continues to display a personal avatar after it loads', () => {
      const personalImage = new Image();
      vi.spyOn(globalThis, 'Image').mockImplementation(function () { return personalImage; });

      const container = renderUser('Amir Vaziry');
      personalImage.dispatchEvent(new Event('load'));

      expect(container.querySelector('img')).toBe(personalImage);
      expect(personalImage).toHaveAttribute('src', '/missing-user-avatar');
    });
  });

  describe('fallback avatar initials', () => {
    const renderFallback = (name:string):string|null => {
      const container = document.createElement('div');

      service.render(
        container,
        { id: '1', name, href: '/api/v3/placeholder_users/1' },
        { hide: true, link: false },
        { hide: false, size: 'default' },
        { isActivated: false },
      );

      return container.querySelector('.op-avatar--fallback')?.textContent ?? null;
    };

    it('uses the first letters of first and last name', () => {
      expect(renderFallback('John Doe')).toBe('JD');
    });

    it('uses a single initial when there is no last name', () => {
      expect(renderFallback('Madonna')).toBe('M');
    });

    it('keeps emoji first names as complete code points', () => {
      expect(renderFallback('🤖 Oliver')).toBe('🤖O');
    });

    it('keeps emoji last names as complete code points', () => {
      expect(renderFallback('Oliver 🤖')).toBe('O🤖');
    });

    it('keeps emoji-only names as complete code points', () => {
      expect(renderFallback('🤖')).toBe('🤖');
    });
  });
});
