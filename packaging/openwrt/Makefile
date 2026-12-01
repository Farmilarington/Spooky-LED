include $(TOPDIR)/rules.mk

PKG_NAME:=spooky-led
PKG_VERSION:=0.6.0
PKG_RELEASE:=1
PKG_LICENSE:=MIT
PKG_LICENSE_FILES:=files/LICENSE
PKG_BUILD_DIR:=$(BUILD_DIR)/$(PKG_NAME)-$(PKG_VERSION)

include $(INCLUDE_DIR)/package.mk

define Package/spooky-led
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=Configurable OpenWrt LED controller
  URL:=https://github.com/Farmilarington/Spooky-LED
  DEPENDS:=+busybox +ubus +jsonfilter
  PKGARCH:=all
endef

define Package/spooky-led/description
  Configurable LED effects, optional ZMS integration and local event detectors.
endef

define Package/spooky-led/conffiles
/etc/spooky-led.conf
endef

define Package/luci-app-spooky-led
  SECTION:=luci
  CATEGORY:=LuCI
  SUBMENU:=3. Applications
  TITLE:=LuCI interface for Spooky LED
  URL:=https://github.com/Farmilarington/Spooky-LED
  DEPENDS:=+spooky-led +luci-base +rpcd +libubox
  PKGARCH:=all
endef

define Package/luci-app-spooky-led/description
  Optional browser interface for Spooky LED settings, service and preview.
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
	$(CP) ./files/. $(PKG_BUILD_DIR)/
endef

define Build/Configure
endef

define Build/Compile
endef

define Package/spooky-led/install
	$(INSTALL_DIR) $(1)/usr/sbin $(1)/etc/init.d $(1)/etc
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/spooky-led.sh $(1)/usr/sbin/spooky-led
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/spooky-led.init $(1)/etc/init.d/spooky-led
	$(INSTALL_CONF) $(PKG_BUILD_DIR)/spooky-led.conf $(1)/etc/spooky-led.conf
endef

define Package/luci-app-spooky-led/install
	$(INSTALL_DIR) $(1)/usr/share/spooky-led $(1)/usr/libexec/rpcd
	$(INSTALL_DIR) $(1)/usr/share/rpcd/acl.d $(1)/usr/share/luci/menu.d
	$(INSTALL_DIR) $(1)/www/luci-static/resources/view/spooky-led
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/spooky-led.conf $(1)/usr/share/spooky-led/default.conf
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/luci/usr/share/spooky-led/config-lib.sh $(1)/usr/share/spooky-led/config-lib.sh
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/luci/usr/libexec/rpcd/spooky-led $(1)/usr/libexec/rpcd/spooky-led
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/luci/usr/share/rpcd/acl.d/luci-app-spooky-led.json $(1)/usr/share/rpcd/acl.d/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/luci/usr/share/luci/menu.d/luci-app-spooky-led.json $(1)/usr/share/luci/menu.d/
	$(INSTALL_DATA) $(PKG_BUILD_DIR)/luci/www/luci-static/resources/view/spooky-led/settings.js $(1)/www/luci-static/resources/view/spooky-led/
endef

define Package/luci-app-spooky-led/postinst
#!/bin/sh
[ -n "$$IPKG_INSTROOT" ] && exit 0
rm -f /tmp/luci-indexcache /tmp/luci-indexcache.*
/etc/init.d/rpcd restart >/dev/null 2>&1 || :
exit 0
endef

$(eval $(call BuildPackage,spooky-led))
$(eval $(call BuildPackage,luci-app-spooky-led))
