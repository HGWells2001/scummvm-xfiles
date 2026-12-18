MODULE := engines/xfiles
MODULE_OBJS := metaengine.o neodb.o asset.o script.o xfiles.o shiloh.o
ifeq ($(ENABLE_XFILES), DYNAMIC_PLUGIN)
PLUGIN := 1
endif
include $(srcdir)/rules.mk
DETECT_OBJS += $(MODULE)/detection.o

# The supported MinGW64 static build links the gameplay runtime by default.
# LOAD_RULES_MK also keeps this out of ScummVM's second, detection-only pass.
ifeq ($(LOAD_RULES_MK):$(WIN32):$(ENABLE_XFILES):$(XFILES_RESEARCH_ONLY),1:1:STATIC_PLUGIN:)
ifneq ($(filter x86_64-%mingw32 x86_64-%windows-gnu,$(shell $(CXX) -dumpmachine)),)
xfiles_bridge := $(srcdir)/engines/xfiles/bridge
xfiles_recipe := $(srcdir)/engines/xfiles/build-shiloh-mingw.sh
xfiles_rust_target := engines/xfiles/rust-target
xfiles_rust_lib := $(xfiles_rust_target)/x86_64-pc-windows-gnu/release/libxfiles_shiloh.a

engines/xfiles/metaengine.o engines/xfiles/shiloh.o engines/xfiles/detection.o: CPPFLAGS += -DUSE_XFILES_SHILOH
engines/xfiles/metaengine.o engines/xfiles/shiloh.o engines/xfiles/detection.o: $(srcdir)/engines/xfiles/module.mk
engines/xfiles/shiloh.o: $(xfiles_rust_lib)
LIBS += $(xfiles_rust_lib) -luserenv -lws2_32 -lbcrypt -lntdll -lsynchronization

$(xfiles_rust_lib): $(xfiles_recipe) $(xfiles_bridge)/Cargo.toml $(xfiles_bridge)/Cargo.lock \
                    $(xfiles_bridge)/rust-toolchain.toml $(wildcard $(xfiles_bridge)/src/*.rs)
	bash "$(xfiles_recipe)" "$(xfiles_bridge)" "$(xfiles_rust_target)"

else
$(error X-Files gameplay requires a MinGW64 compiler. Set XFILES_RESEARCH_ONLY=1 for the research viewer)
endif
endif
