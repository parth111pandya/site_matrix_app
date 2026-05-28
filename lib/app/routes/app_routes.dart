abstract class AppRoutes {
  AppRoutes._();

  static const home = '/';
  static const login = '/login';

  // Companies
  static const companyList = '/companies';
  static const companyDetail = '/companies/detail';
  static const companyForm = '/companies/form';
  static const companyMap = '/companies/map';

  // Projects
  static const projectDetail = '/projects/detail';
  static const projectForm = '/projects/form';

  // Contacts
  static const contactDetail = '/contacts/detail';
  static const contactForm = '/contacts/form';

  // Camera / AI capture
  static const camera = '/camera';
  static const billboardReview = '/camera/review';

  // Lead pipeline
  static const pipeline = '/pipeline';

  // Settings / admin
  static const settings = '/settings';
  static const analytics = '/analytics';
  static const export = '/export';
}
