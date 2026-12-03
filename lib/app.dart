
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart'
    show FirebaseAuth;
import 'package:cloud_firestore/cloud_firestore.dart'
    show FirebaseFirestore;

import 'core/theme/app_theme.dart';

// Authentication
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/screens/auth_gate.dart';

// User Profile
import 'features/profile/data/datasources/user_remote_datasource.dart';
import 'features/profile/data/repositories/user_repository_impl.dart';
import 'features/profile/domain/repositories/user_repository.dart';

// Tasks
import 'features/tasks/data/datasources/task_remote_datasource.dart';
import 'features/tasks/data/repositories/task_repository_impl.dart';
import 'features/tasks/domain/repositories/task_repository.dart';
import 'features/tasks/presentation/providers/task_provider.dart';

// Categories
import 'features/categories/data/datasources/category_remote_datasource.dart';
import 'features/categories/data/repositories/category_repository_impl.dart';
import 'features/categories/domain/repositories/category_repository.dart';
import 'features/categories/presentation/providers/category_provider.dart';

class TaskBuddyApp extends StatelessWidget {
  const TaskBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Authentication DataSource
        Provider<AuthRemoteDataSource>(
          create: (_) => AuthRemoteDataSource(
            FirebaseAuth.instance,
          ),
        ),

        // User Profile DataSource
        Provider<UserRemoteDataSource>(
          create: (_) => UserRemoteDataSource(
            FirebaseFirestore.instance,
          ),
        ),

        // User Profile Repository
        ProxyProvider<UserRemoteDataSource, UserRepository>(
          update: (_, dataSource, _) {
            return UserRepositoryImpl(dataSource);
          },
        ),

        // Authentication Repository
        ProxyProvider2<
            AuthRemoteDataSource,
            UserRepository,
            AuthRepositoryImpl>(
          update: (_, authDataSource, userRepository, _) {
            return AuthRepositoryImpl(
              authDataSource,
              userRepository,
            );
          },
        ),

        // Authentication Provider
        ChangeNotifierProxyProvider<AuthRepositoryImpl, AuthProvider>(
          create: (context) => AuthProvider(
            context.read<AuthRepositoryImpl>(),
          ),
          update: (_, repository, previousProvider) {
            return previousProvider ?? AuthProvider(repository);
          },
        ),

        // Task DataSource
        Provider<TaskRemoteDataSource>(
          create: (_) => TaskRemoteDataSource(
            FirebaseFirestore.instance,
          ),
        ),

        // Task Repository
        ProxyProvider<TaskRemoteDataSource, TaskRepository>(
          update: (_, dataSource, _) {
            return TaskRepositoryImpl(dataSource);
          },
        ),

        // Task Provider
        ChangeNotifierProxyProvider<TaskRepository, TaskProvider>(
          create: (context) => TaskProvider(
            context.read<TaskRepository>(),
          ),
          update: (_, repository, previousProvider) {
            return previousProvider ?? TaskProvider(repository);
          },
        ),

        // Category DataSource
        Provider<CategoryRemoteDataSource>(
          create: (_) => CategoryRemoteDataSource(
            FirebaseFirestore.instance,
          ),
        ),

        // Category Repository
        ProxyProvider<CategoryRemoteDataSource, CategoryRepository>(
          update: (_, dataSource, _) {
            return CategoryRepositoryImpl(dataSource);
          },
        ),

        // Category Provider
        ChangeNotifierProxyProvider2<
            CategoryRepository,
            TaskRepository,
            CategoryProvider>(
          create: (context) => CategoryProvider(
            context.read<CategoryRepository>(),
            context.read<TaskRepository>(),
          ),
          update: (_, categoryRepository, taskRepository, previousProvider) {
            return previousProvider ??
                CategoryProvider(
                  categoryRepository,
                  taskRepository,
                );
          },
        ),
      ],
      child: MaterialApp(
        title: 'TaskBuddy',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthGate(),
      ),
    );
  }
}
