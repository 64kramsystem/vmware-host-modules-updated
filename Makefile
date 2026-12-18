MODULES = vmmon vmnet
SUBDIRS = $(MODULES:%=%-only)
TARBALLS = $(MODULES:%=%.tar)
MODFILES = $(foreach mod,$(MODULES),$(mod)-only/$(mod).ko)
VM_UNAME = $(shell uname -r)
MODDIR = /lib/modules/$(VM_UNAME)/misc

MODINFO = /sbin/modinfo
DEPMOD = /sbin/depmod

# .gitignore lists the build products, so the tarballs hold only the sources, without needing git.
%.tar: FORCE
	tar -X .gitignore -cf $@ $(@:.tar=-only)

.PHONY: FORCE subdirs $(SUBDIRS) clean tarballs

subdirs: retiredcheck $(SUBDIRS)

FORCE:

$(SUBDIRS):
	$(MAKE) -C $@ $(MAKECMDGOALS)

retiredcheck:
	@test -f RETIRED && cat RETIRED || true

install: retiredcheck $(MODFILES)
	@for f in $(MODFILES); do \
	    mver=$$($(MODINFO) -F vermagic $$f);\
	    mver=$${mver%% *};\
	    test "$${mver}" = "$(VM_UNAME)" \
	        || ( echo "Version mismatch: module $$f $${mver}, kernel $(VM_UNAME)" ; exit 1 );\
	done
	install -D -t $(DESTDIR)$(MODDIR) $(MODFILES)
	strip --strip-debug $(MODULES:%=$(DESTDIR)$(MODDIR)/%.ko)
	if test -z "$(DESTDIR)"; then $(DEPMOD) -a $(VM_UNAME); fi

clean: $(SUBDIRS)
	rm -f *.o

tarballs: $(TARBALLS)

