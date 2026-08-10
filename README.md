# Giroz ERP

Flutter ERP foundation using **feature-first Clean Architecture** + **Cubit** (`flutter_bloc`) + **get_it**.

## Run

```bash
flutter pub get
flutter run
```

## Architecture

```
lib/
  core/                 # theme, settings, shared widgets/utils
  features/
    sales/
    hr/
    task_manager/
    crm/
      domain/           # entities, repositories, usecases
      data/             # local mock datasources + repository impl
      presentation/     # cubits + placeholder pages
  injection_container.dart
  app.dart
  main.dart
```

## Features

| Module | Submodules |
|--------|------------|
| Sales | Quotations, Orders, Deliveries, Returns |
| HR | Employees, Attendance, Leave Requests, Payroll |
| Task Manager | Tasks, Projects, Assignments |
| CRM | Leads, Customers, Opportunities |

Each list cubit supports **load / search / status filter / add / update** against in-memory mock data.

## Theme & Localization

- Material 3 light + dark via `AppSettingsCubit`
- English + Arabic (`AppLocalizations`) with LTR/RTL
- Persist theme/locale with `shared_preferences`
- Open **Settings** from the floating gear on the home shell

## Next

Replace placeholder list screens with design screenshots module-by-module. Domain/data layers stay as-is.
