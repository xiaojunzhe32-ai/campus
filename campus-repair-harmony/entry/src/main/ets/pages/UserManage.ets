import router from '@ohos.router';
import { httpClient } from '../http/HttpClient';
import { ApiConfig } from '../http/ApiConfig';
import { User, UserRole, getRoleName } from '../model/User';

interface PageData {
  records: User[];
  total: number;
  pages: number;
  current: number;
}

interface UserStatsResponse {
  studentCount: number;
  staffCount: number;
  adminCount: number;
}

interface UserListParams {
  pageNum: number;
  pageSize: number;
  role?: number;
}

interface UserListParamsRecord extends Record<string, string | number> {
  pageNum: number;
  pageSize: number;
  role: number;
}

@Entry
@Component
struct UserManage {
  @State users: User[] = [];
  @State userStats: UserStatsResponse = { studentCount: 0, staffCount: 0, adminCount: 0 };
  @State isLoading: boolean = true;
  @State currentPage: number = 1;
  @State totalPages: number = 1;
  @State selectedRole: number = -1; // -1表示全部

  async aboutToAppear(): Promise<void> {
    await Promise.all([
      this.loadUsers(),
      this.loadUserStats()
    ]);
    this.isLoading = false;
  }

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Text('←')
          .fontSize(22)
          .fontColor('#FFFFFF')
          .onClick(() => {
            router.back();
          })

        Text('用户管理')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .margin({ left: 16 })
      }
      .width('100%')
      .height(50)
      .padding({ left: 20, right: 20 })
      .backgroundColor('#667eea')

      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(50)
            .height(50)
            .color('#667eea')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        // 统计卡片
        Row() {
          StatsMiniCard({ title: '学生', value: this.userStats.studentCount, color: '#26de81' })
          StatsMiniCard({ title: '维修工', value: this.userStats.staffCount, color: '#FF9F43' })
          StatsMiniCard({ title: '管理员', value: this.userStats.adminCount, color: '#764ba2' })
        }
        .width('92%')
        .margin({ top: 16 })
        .justifyContent(FlexAlign.SpaceBetween)

        // 角色筛选
        Row() {
          RoleFilterBtn({ label: '全部', role: -1, selected: this.selectedRole === -1, onSelected: () => { this.selectedRole = -1; this.currentPage = 1; this.loadUsers(); } })
          RoleFilterBtn({ label: '学生', role: 0, selected: this.selectedRole === 0, onSelected: () => { this.selectedRole = 0; this.currentPage = 1; this.loadUsers(); } })
          RoleFilterBtn({ label: '维修工', role: 1, selected: this.selectedRole === 1, onSelected: () => { this.selectedRole = 1; this.currentPage = 1; this.loadUsers(); } })
          RoleFilterBtn({ label: '管理员', role: 2, selected: this.selectedRole === 2, onSelected: () => { this.selectedRole = 2; this.currentPage = 1; this.loadUsers(); } })
        }
        .width('92%')
        .margin({ top: 16 })
        .justifyContent(FlexAlign.SpaceBetween)

        // 用户列表
        List() {
          ForEach(this.users, (user: User) => {
            ListItem() {
              UserCard({ user: user })
            }
          }, (user: User) => user.id.toString())
        }
        .width('92%')
        .layoutWeight(1)
        .margin({ top: 16 })
        .scrollBar(BarState.Auto)

        // 分页控制
        Row() {
          Button('上一页')
            .fontSize(12)
            .height(32)
            .backgroundColor(this.currentPage > 1 ? '#667eea' : '#CCCCCC')
            .fontColor('#FFFFFF')
            .enabled(this.currentPage > 1)
            .onClick(() => {
              if (this.currentPage > 1) {
                this.currentPage--;
                this.loadUsers();
              }
            })

          Text(`${this.currentPage}/${this.totalPages}`)
            .fontSize(14)
            .fontColor('#333333')
            .margin({ left: 16, right: 16 })

          Button('下一页')
            .fontSize(12)
            .height(32)
            .backgroundColor(this.currentPage < this.totalPages ? '#667eea' : '#CCCCCC')
            .fontColor('#FFFFFF')
            .enabled(this.currentPage < this.totalPages)
            .onClick(() => {
              if (this.currentPage < this.totalPages) {
                this.currentPage++;
                this.loadUsers();
              }
            })
        }
        .width('92%')
        .margin({ top: 12, bottom: 16 })
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8F9FC')
  }

  private convertParams(params: UserListParams): UserListParamsRecord {
    const result: UserListParamsRecord = {
      pageNum: params.pageNum,
      pageSize: params.pageSize,
      role: params.role !== undefined ? params.role : -1
    };
    return result;
  }

  async loadUsers(): Promise<void> {
    try {
      const params: UserListParams = {
        pageNum: this.currentPage,
        pageSize: 10
      };
      if (this.selectedRole >= 0) {
        params.role = this.selectedRole;
      }

      const response = await httpClient.get<PageData>(ApiConfig.ADMIN_USERS, this.convertParams(params));
      if (response.code === 200 && response.data) {
        this.users = response.data.records;
        this.totalPages = response.data.pages;
      }
    } catch (error) {
      console.error('加载用户失败:', error);
    }
  }

  async loadUserStats(): Promise<void> {
    try {
      const response = await httpClient.get<UserStatsResponse>(ApiConfig.ADMIN_USER_STATS);
      if (response.code === 200 && response.data) {
        this.userStats = response.data;
      }
    } catch (error) {
      console.error('加载统计失败:', error);
    }
  }
}

// 小统计卡片
@Component
struct StatsMiniCard {
  @Prop title: string = '';
  @Prop value: number = 0;
  @Prop color: string = '#667eea';

  build() {
    Column() {
      Text(this.value.toString())
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.color)
      Text(this.title)
        .fontSize(12)
        .fontColor('#888888')
        .margin({ top: 4 })
    }
    .width('30%')
    .height(60)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
    .justifyContent(FlexAlign.Center)
    .shadow({ radius: 4, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 2 })
  }
}

// 角色筛选按钮
@Component
struct RoleFilterBtn {
  @Prop label: string = '';
  @Prop role: number = -1;
  @Prop selected: boolean = false;
  onSelected: () => void = () => {};

  build() {
    Button(this.label)
      .fontSize(12)
      .height(32)
      .backgroundColor(this.selected ? '#667eea' : '#FFFFFF')
      .fontColor(this.selected ? '#FFFFFF' : '#666666')
      .borderRadius(16)
      .border({ width: this.selected ? 0 : 1, color: '#EEEEEE' })
      .onClick(() => {
        this.onSelected();
      })
  }
}

// 用户卡片
@Component
struct UserCard {
  @Prop user: User;

  build() {
    Column() {
      Row() {
        // 角色图标
        Column() {
          Text(this.user.role === UserRole.STUDENT ? '👤' : (this.user.role === UserRole.REPAIRMAN ? '🔧' : '👑'))
            .fontSize(24)
        }
        .width(50)
        .height(50)
        .backgroundColor(this.user.role === UserRole.STUDENT ? '#E8F5E9' : (this.user.role === UserRole.REPAIRMAN ? '#FFF3E0' : '#F3E5F5'))
        .borderRadius(25)
        .justifyContent(FlexAlign.Center)

        Column() {
          Text(this.user.name)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')

          Text(getRoleName(this.user.role))
            .fontSize(12)
            .fontColor('#888888')
            .margin({ top: 4 })

          if (this.user.phone) {
            Text('📱 ' + this.user.phone)
              .fontSize(12)
              .fontColor('#666666')
              .margin({ top: 4 })
          }
        }
        .margin({ left: 12 })
        .layoutWeight(1)

        Column() {
          Text('ID: ' + this.user.userId)
            .fontSize(10)
            .fontColor('#AAAAAA')
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')

      if (this.user.dormitory) {
        Row() {
          Text('📍 ' + this.user.dormitory + ' ' + (this.user.roomNumber || ''))
            .fontSize(12)
            .fontColor('#666666')
        }
        .width('100%')
        .margin({ top: 8 })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 12 })
    .shadow({ radius: 4, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 2 })
  }
}