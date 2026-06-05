import 'package:admin_panel/core/constants/app_constants.dart';
import 'package:admin_panel/widgets/admin_app_bar.dart';
import 'package:admin_panel/widgets/admin_sidebar.dart';
import 'package:flutter/material.dart';

enum _LayoutMode { mobile, tablet, desktop }

class ResponsiveLayout extends StatefulWidget {
  const ResponsiveLayout({
    super.key,
    required this.currentRoute,
    required this.child,
  });

  final String currentRoute;
  final Widget child;

  @override
  State<ResponsiveLayout> createState() => _ResponsiveLayoutState();
}

class _ResponsiveLayoutState extends State<ResponsiveLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSidebarCollapsed = false;

  _LayoutMode _layoutModeForWidth(double width) {
    if (width < AppConstants.mobileBreakpoint) {
      return _LayoutMode.mobile;
    }
    if (width < AppConstants.desktopBreakpoint) {
      return _LayoutMode.tablet;
    }
    return _LayoutMode.desktop;
  }

  String _pageTitle() {
    return AdminMenuItem.fromRoute(widget.currentRoute)?.label ?? 'Dashboard';
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layoutMode = _layoutModeForWidth(constraints.maxWidth);

        return switch (layoutMode) {
          _LayoutMode.mobile => _buildMobileLayout(),
          _LayoutMode.tablet => _buildTabletLayout(),
          _LayoutMode.desktop => _buildDesktopLayout(isCollapsible: false),
        };
      },
    );
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AdminAppBar(
        title: _pageTitle(),
        showMenuButton: true,
        onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      drawer: AdminDrawer(currentRoute: widget.currentRoute),
      body: _ContentArea(child: widget.child),
    );
  }

  Widget _buildTabletLayout() {
    return Scaffold(
      appBar: AdminAppBar(title: _pageTitle()),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminSidebar(
            currentRoute: widget.currentRoute,
            isCollapsed: _isSidebarCollapsed,
            onToggleCollapse: () {
              setState(() {
                _isSidebarCollapsed = !_isSidebarCollapsed;
              });
            },
          ),
          Expanded(child: _ContentArea(child: widget.child)),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout({required bool isCollapsible}) {
    return Scaffold(
      appBar: AdminAppBar(title: _pageTitle()),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminSidebar(
            currentRoute: widget.currentRoute,
            isCollapsed: isCollapsible ? _isSidebarCollapsed : false,
            onToggleCollapse: isCollapsible
                ? () {
                    setState(() {
                      _isSidebarCollapsed = !_isSidebarCollapsed;
                    });
                  }
                : null,
          ),
          Expanded(child: _ContentArea(child: widget.child)),
        ],
      ),
    );
  }
}

class _ContentArea extends StatelessWidget {
  const _ContentArea({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      child: child,
    );
  }
}
