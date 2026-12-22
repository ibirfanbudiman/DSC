import React from 'react';
import { Plugin } from '@nocobase/client-v2';

function MyBOSSystemSettingsPage() {
  return React.createElement(
    'div',
    { style: { padding: 24, fontFamily: 'Arial, sans-serif' } },
    React.createElement('h2', null, 'MyBOS System Settings'),
    React.createElement('p', null, 'Administrative shortcuts for the MyBOS application.'),
    React.createElement(
      'p',
      null,
      React.createElement('a', { href: '/v/admin/settings' }, 'Open NocoBase System Settings'),
    ),
    React.createElement(
      'p',
      null,
      React.createElement('a', { href: '/v/admin/settings/data-sources' }, 'Open Data Source Manager'),
    ),
  );
}

export class PluginMyBOSSystemSettingsClient extends Plugin {
  async load() {
    this.router.add('mybos.systemSettings', {
      path: '/mybos/system-settings',
      componentLoader: async () => ({ default: MyBOSSystemSettingsPage }),
    });

    this.pluginSettingsManager.addMenuItem({
      key: 'mybos-system-settings',
      title: 'MyBOS System Settings',
      icon: 'SettingOutlined',
    });

    this.pluginSettingsManager.addPageTabItem({
      menuKey: 'mybos-system-settings',
      key: 'index',
      title: 'Overview',
      component: MyBOSSystemSettingsPage,
    });
  }
}
