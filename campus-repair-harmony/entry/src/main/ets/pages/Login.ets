import router from '@ohos.router';
import { httpClient } from '../http/HttpClient';
import { ApiConfig } from '../http/ApiConfig';
import { StorageUtil } from '../utils/Storage';
import { ApiResponse } from '../model/Response';
import { User, UserRole, getRoleName } from '../model/User';

// 用户信息结构
class UserInfo {
  id: number = 0;
  username: string = '';
  realName: string = '';
  phone: string = '';
  role: number = 0;
  avatarUrl: string = '';
  dormitory: string = '';
  roomNumber: string = '';
}

// 登录响应结构
class LoginResponse {
  token: string = '';
  userInfo: UserInfo = new UserInfo();
}

// 登录请求参数
class LoginRequest {
  username: string = '';
  password: string = '';
}

// 注册请求参数
class RegisterRequest {
  username: string = '';
  password: string = '';
  realName: string = '';
  phone: string = '';
  role: number = UserRole.STUDENT;
}

@Entry
@Component
struct Login {
  @State userId: string = '';
  @State password: string = '';
  @State name: string = '';
  @State phone: string = '';
  @State isRegister: boolean = false;
  @State isLoading: boolean = false;
  @State errorMessage: string = '';
  @State selectedRole: number = 0; // 0学生 1维修员 2管理员

  build() {
    Column() {
      // 顶部渐变装饰区
      Column() {
        // Logo区域
        Column() {
          Row() {
            Text('🔧')
              .fontSize(36)
            Text('校园报修')
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .margin({ left: 8 })
          }
          Text('快速报修 · 实时追踪 · 智能助手')
            .fontSize(12)
            .fontColor('rgba(255,255,255,0.8)')
            .margin({ top: 8 })
        }
        .margin({ top: 60 })
      }
      .width('100%')
      .height(180)
      .linearGradient({
        angle: 135,
        colors: [['#667eea', 0], ['#764ba2', 1]]
      })

      // 主体内容区
      Column() {
        // 卡片容器
        Column() {
          // 标题
          Text(this.isRegister ? '创建账户' : '欢迎回来')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .margin({ top: 24, bottom: 8 })

          Text(this.isRegister ? '注册新账号开始使用' : '登录您的账户继续')
            .fontSize(14)
            .fontColor('#888888')
            .margin({ bottom: 24 })

          // 角色选择（仅登录时显示）
          if (!this.isRegister) {
            Row() {
              RoleTab({ label: '学生', icon: '👨‍🎓', selected: this.selectedRole === 0, onSelected: () => { this.selectedRole = 0; } })
              RoleTab({ label: '维修员', icon: '👨‍🔧', selected: this.selectedRole === 1, onSelected: () => { this.selectedRole = 1; } })
              RoleTab({ label: '管理员', icon: '👨‍💼', selected: this.selectedRole === 2, onSelected: () => { this.selectedRole = 2; } })
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceEvenly)
            .margin({ bottom: 20 })
          }

          // 用户ID输入
          Column() {
            Row() {
              Text('👤')
                .fontSize(18)
                .margin({ right: 8 })
              TextInput({ placeholder: '请输入用户ID', text: this.userId })
                .layoutWeight(1)
                .height(44)
                .backgroundColor('#F5F7FA')
                .borderRadius(22)
                .padding({ left: 16, right: 16 })
                .placeholderColor('#AAAAAA')
                .onChange((value: string) => {
                  this.userId = value;
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .margin({ bottom: 16 })

          // 密码输入
          Column() {
            Row() {
              Text('🔒')
                .fontSize(18)
                .margin({ right: 8 })
              TextInput({ placeholder: '请输入密码', text: this.password })
                .layoutWeight(1)
                .height(44)
                .type(InputType.Password)
                .backgroundColor('#F5F7FA')
                .borderRadius(22)
                .padding({ left: 16, right: 16 })
                .placeholderColor('#AAAAAA')
                .onChange((value: string) => {
                  this.password = value;
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .margin({ bottom: 16 })

          // 注册表单额外字段
          if (this.isRegister) {
            Column() {
              Row() {
                Text('📛')
                  .fontSize(18)
                  .margin({ right: 8 })
                TextInput({ placeholder: '请输入姓名', text: this.name })
                  .layoutWeight(1)
                  .height(44)
                  .backgroundColor('#F5F7FA')
                  .borderRadius(22)
                  .padding({ left: 16, right: 16 })
                  .placeholderColor('#AAAAAA')
                  .onChange((value: string) => {
                    this.name = value;
                  })
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
            }
            .width('100%')
            .margin({ bottom: 16 })

            Column() {
              Row() {
                Text('📱')
                  .fontSize(18)
                  .margin({ right: 8 })
                TextInput({ placeholder: '请输入手机号', text: this.phone })
                  .layoutWeight(1)
                  .height(44)
                  .type(InputType.PhoneNumber)
                  .backgroundColor('#F5F7FA')
                  .borderRadius(22)
                  .padding({ left: 16, right: 16 })
                  .placeholderColor('#AAAAAA')
                  .onChange((value: string) => {
                    this.phone = value;
                  })
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
            }
            .width('100%')
            .margin({ bottom: 16 })
          }

          // 错误提示
          if (this.errorMessage) {
            Row() {
              Text('⚠️')
                .fontSize(14)
                .fontColor('#F44336')
              Text(this.errorMessage)
                .fontSize(14)
                .fontColor('#F44336')
                .margin({ left: 4 })
            }
            .width('100%')
            .padding({ left: 16 })
            .margin({ bottom: 12 })
          }

          // 登录/注册按钮
          Button(this.isRegister ? '立即注册' : '登录')
            .width('100%')
            .height(48)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .backgroundColor(this.isRegister ? '#667eea' : '#764ba2')
            .borderRadius(24)
            .enabled(!this.isLoading)
            .margin({ top: 8 })
            .onClick(() => {
              this.handleLoginRegister();
            })

          // 切换登录/注册
          Row() {
            Text(this.isRegister ? '已有账号？' : '没有账号？')
              .fontSize(14)
              .fontColor('#888888')
            Text(this.isRegister ? '立即登录' : '立即注册')
              .fontSize(14)
              .fontColor('#667eea')
              .fontWeight(FontWeight.Medium)
              .margin({ left: 4 })
              .onClick(() => {
                this.isRegister = !this.isRegister;
                this.errorMessage = '';
              })
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .margin({ top: 20 })
        }
        .width('88%')
        .padding(24)
        .backgroundColor('#FFFFFF')
        .borderRadius(20)
        .shadow({ radius: 20, color: 'rgba(102,126,234,0.15)', offsetX: 0, offsetY: 10 })
        .margin({ top: -30 })

        // 底部提示
        Column() {
          Row() {
            Text('🤖')
              .fontSize(16)
            Text('智能AI助手全天候为您解答问题')
              .fontSize(12)
              .fontColor('#AAAAAA')
              .margin({ left: 4 })
          }
          .margin({ top: 24 })
        }
      }
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FC')
  }

  // 处理登录/注册
  async handleLoginRegister(): Promise<void> {
    if (!this.userId || !this.password) {
      this.errorMessage = '请输入用户ID和密码';
      return;
    }

    if (this.isRegister && (!this.name || !this.phone)) {
      this.errorMessage = '请填写完整注册信息';
      return;
    }

    this.isLoading = true;
    this.errorMessage = '';

    try {
      if (this.isRegister) {
        const registerRequest = new RegisterRequest();
        registerRequest.username = this.userId;
        registerRequest.password = this.password;
        registerRequest.realName = this.name;
        registerRequest.phone = this.phone;
        registerRequest.role = UserRole.STUDENT;

        const response = await httpClient.post<User>(ApiConfig.AUTH_REGISTER, registerRequest);

        if (response.code === 200) {
          this.errorMessage = '注册成功，请登录';
          this.isRegister = false;
        } else {
          this.errorMessage = response.message || '注册失败';
        }
      } else {
        const loginRequest = new LoginRequest();
        loginRequest.username = this.userId;
        loginRequest.password = this.password;

        const response = await httpClient.post<LoginResponse>(ApiConfig.AUTH_LOGIN, loginRequest);

        if (response.code === 200 && response.data) {
          await StorageUtil.setToken(response.data.token);
          const user: User = {
            id: response.data.userInfo.id,
            userId: response.data.userInfo.username,
            username: response.data.userInfo.username,
            name: response.data.userInfo.realName,
            realName: response.data.userInfo.realName,
            role: response.data.userInfo.role,
            phone: response.data.userInfo.phone,
            dormitory: response.data.userInfo.dormitory,
            roomNumber: response.data.userInfo.roomNumber,
            createTime: ''
          };
          await StorageUtil.setUser(user);
          router.replaceUrl({ url: 'pages/Home' });
        } else {
          this.errorMessage = response.message || '登录失败';
        }
      }
    } catch (error) {
      this.errorMessage = '网络连接失败';
    } finally {
      this.isLoading = false;
    }
  }
}

// 角色选择标签组件
@Component
struct RoleTab {
  @Prop label: string = '';
  @Prop icon: string = '';
  @Prop selected: boolean = false;
  onSelected: () => void = () => {};

  build() {
    Column() {
      Text(this.icon)
        .fontSize(24)
      Text(this.label)
        .fontSize(12)
        .fontColor(this.selected ? '#667eea' : '#888888')
        .margin({ top: 4 })
    }
    .width(80)
    .height(70)
    .backgroundColor(this.selected ? 'rgba(102,126,234,0.1)' : '#F5F7FA')
    .borderRadius(12)
    .justifyContent(FlexAlign.Center)
    .border({
      width: this.selected ? 2 : 0,
      color: '#667eea'
    })
    .onClick(() => {
      this.onSelected();
    })
  }
}