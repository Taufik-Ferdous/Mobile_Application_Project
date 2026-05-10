import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../controllers/auth_controller.dart';
import '../controllers/media_controller.dart';
import '../controllers/calendar_controller.dart';
import '../middleware/auth_middleware.dart';

class ApiRouter {
  Router get router {
    final router = Router();

    final authController = AuthController();
    final mediaController = MediaController();
    final calendarController = CalendarController();

    // Public Auth routes
    router.mount('/auth', authController.router.call);

    // Public Media routes (get media)
    router.mount('/media', mediaController.publicRouter.call);

    // Public User Lists routes
    router.mount('/user', mediaController.userListsRouter.call);

    // Protected Calendar routes
    final protectedCalendarHandler = const Pipeline()
        .addMiddleware(AuthMiddleware.requireAuth)
        .addHandler(calendarController.router.call);
    
    router.all('/calendar/<ignored|.*>', protectedCalendarHandler);

    // Protected Media Status updates & Add Media
    final protectedMediaHandler = const Pipeline()
        .addMiddleware(AuthMiddleware.requireAuth)
        .addHandler(mediaController.protectedRouter.call);

    router.mount('/media/secure', protectedMediaHandler);

    return router;
  }
}
