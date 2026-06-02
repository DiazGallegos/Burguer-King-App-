// ignore_for_file: avoid_print

import 'dart:io';
import 'dart:convert';

void main() async {
  print('====================================================');
  print('🚀 GitHub Repository Integrator for Burger King 🚀');
  print('====================================================\n');

  // 1. Check if git is installed
  try {
    final result = await Process.run('git', ['--version']);
    if (result.exitCode != 0) {
      print('❌ Git is not installed or not in your PATH.');
      exit(1);
    }
    print('✅ Git detected: ${result.stdout.toString().trim()}');
  } catch (e) {
    print('❌ Git is not installed or not in your PATH. Please install Git first.');
    exit(1);
  }

  // 2. Initialize Git if needed
  final gitDir = Directory('.git');
  if (!await gitDir.exists()) {
    print('📦 Initializing local Git repository...');
    final initResult = await Process.run('git', ['init']);
    print(initResult.stdout);
  } else {
    print('📦 Local Git repository already initialized.');
  }

  // 3. Check for existing remote
  String? remoteUrl;
  final remoteResult = await Process.run('git', ['remote', 'get-url', 'origin']);
  if (remoteResult.exitCode == 0) {
    remoteUrl = remoteResult.stdout.toString().trim();
    print('🔗 Existing remote found: $remoteUrl');
    stdout.write('Would you like to use this remote? (y/n): ');
    final answer = stdin.readLineSync()?.trim().toLowerCase();
    if (answer != 'y' && answer != 'yes') {
      remoteUrl = null;
    }
  }

  // 4. Get remote URL from user if not set
  if (remoteUrl == null) {
    while (true) {
      stdout.write('📝 Enter your GitHub Repository URL (e.g., https://github.com/username/repo.git):\n> ');
      final input = stdin.readLineSync()?.trim();
      if (input != null && input.isNotEmpty) {
        if (input.startsWith('http') || input.startsWith('git@')) {
          remoteUrl = input;
          break;
        } else {
          print('⚠️ Please enter a valid Git URL (starts with https:// or git@).');
        }
      }
    }

    // Remove existing origin if it exists to avoid errors
    await Process.run('git', ['remote', 'remove', 'origin']);
    
    // Add remote
    print('🔗 Adding remote origin: $remoteUrl');
    final addRemoteResult = await Process.run('git', ['remote', 'add', 'origin', remoteUrl]);
    if (addRemoteResult.exitCode != 0) {
      print('❌ Failed to add remote: ${addRemoteResult.stderr}');
      exit(1);
    }
  }

  // 5. Stage all files
  print('📂 Staging all project files...');
  final addResult = await Process.run('git', ['add', '.']);
  if (addResult.exitCode != 0) {
    print('❌ Failed to stage files: ${addResult.stderr}');
    exit(1);
  }

  // 6. Commit changes
  print('💾 Committing files locally...');
  // Check if there are changes to commit
  final statusResult = await Process.run('git', ['status', '--porcelain']);
  if (statusResult.stdout.toString().trim().isEmpty) {
    print('ℹ️ No new changes to commit (working tree clean).');
  } else {
    final commitResult = await Process.run('git', ['commit', '-m', 'Initial commit of Burger King app']);
    print(commitResult.stdout);
  }

  // 7. Rename branch to main
  print('🌿 Setting active branch to "main"...');
  await Process.run('git', ['branch', '-M', 'main']);

  // 8. Handle existing remote README.md (Merging unrelated histories)
  print('\n⚠️ Handling existing remote repository files (like README.md)...');
  print('Since the remote repository already has a README.md, we will pull it.');
  print('Choose how to resolve potential conflicts (e.g., if both have README.md):');
  print('1) 🛡️ Keep LOCAL files (Recommended - keeps your local files if there is a conflict)');
  print('2) ☁️ Keep REMOTE files (Uses remote files if there is a conflict)');
  print('3) ⚡ Force Push (CAUTION: Overwrites the remote repository completely)');
  
  String choice = '';
  while (choice != '1' && choice != '2' && choice != '3') {
    stdout.write('Select an option (1, 2, or 3): ');
    choice = stdin.readLineSync()?.trim() ?? '1';
  }

  if (choice == '3') {
    print('⚡ Performing Force Push to origin main...');
    final pushResult = await runGitCommandWithProgress(['push', '-u', 'origin', 'main', '--force']);
    if (pushResult == 0) {
      print('\n🎉 Success! The project has been force-pushed to the remote repository.');
    } else {
      print('\n❌ Failed to push. Please check your credentials and repository settings.');
    }
  } else {
    final strategy = choice == '1' ? 'ours' : 'theirs';
    print('📥 Pulling from remote with "--allow-unrelated-histories -X $strategy"...');
    
    // First, fetch
    await Process.run('git', ['fetch', 'origin']);
    
    // Pull
    final pullResult = await Process.run('git', [
      'pull',
      'origin',
      'main',
      '--allow-unrelated-histories',
      '-X',
      strategy,
      '-m',
      'Merge remote branch main with unrelated histories'
    ]);

    if (pullResult.exitCode != 0) {
      print('⚠️ Warning during pull: ${pullResult.stderr}');
      print('Attempting to push anyway...');
    } else {
      print('✅ Merge completed successfully.');
    }

    // Push
    print('📤 Pushing code to GitHub main branch...');
    final pushResult = await runGitCommandWithProgress(['push', '-u', 'origin', 'main']);
    if (pushResult == 0) {
      print('\n🎉 Success! The project has been uploaded to your GitHub repository.');
    } else {
      print('\n❌ Failed to push. If you have authentication or permission issues, please make sure you have set up your GitHub credentials (SSH key or Personal Access Token).');
    }
  }
}

// Helper to run long running commands with live output
Future<int> runGitCommandWithProgress(List<String> arguments) async {
  final process = await Process.start('git', arguments);
  
  // Pipe output
  process.stdout.transform(utf8.decoder).listen((data) {
    stdout.write(data);
  });
  process.stderr.transform(utf8.decoder).listen((data) {
    stderr.write(data);
  });

  return await process.exitCode;
}
