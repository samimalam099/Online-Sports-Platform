import {
  Injectable,
  OnModuleInit,
  NotFoundException,
  BadRequestException,
  Logger,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { INITIAL_POLICIES } from './policies.constants';
import { PolicyType } from '@prisma/client';
import { CreatePolicyVersionDto } from './dto/create-policy-version.dto';

@Injectable()
export class PoliciesService implements OnModuleInit {
  private readonly logger = new Logger(PoliciesService.name);

  constructor(private readonly prisma: PrismaService) {}

  async onModuleInit() {
    await this.seedInitialPolicies();
  }

  async seedInitialPolicies() {
    try {
      for (const policy of INITIAL_POLICIES) {
        const typeEnum = policy.type as PolicyType;
        const existingDoc = await this.prisma.policyDocument.findUnique({
          where: { type: typeEnum },
          include: { versions: true },
        });

        if (!existingDoc) {
          const doc = await this.prisma.policyDocument.create({
            data: {
              type: typeEnum,
              title: policy.title,
              description: policy.description,
              isMandatory: true,
            },
          });

          await this.prisma.policyVersion.create({
            data: {
              policyDocumentId: doc.id,
              version: '1.0',
              content: policy.content,
              contentHindi: policy.contentHindi || null,
              summary: policy.summary,
              isPublished: true,
              effectiveDate: new Date(),
              changelog: 'Initial published version for Playxera platform launch.',
            },
          });
          this.logger.log(`Initialized policy document: ${policy.title} (v1.0)`);
        } else if (existingDoc.versions.length === 0) {
          await this.prisma.policyVersion.create({
            data: {
              policyDocumentId: existingDoc.id,
              version: '1.0',
              content: policy.content,
              contentHindi: policy.contentHindi || null,
              summary: policy.summary,
              isPublished: true,
              effectiveDate: new Date(),
              changelog: 'Initial published version for Playxera platform launch.',
            },
          });
        } else if (policy.contentHindi) {
          const latest = existingDoc.versions[0];
          if (latest && latest.contentHindi !== policy.contentHindi) {
            await this.prisma.policyVersion.update({
              where: { id: latest.id },
              data: {
                contentHindi: policy.contentHindi,
                content: policy.content,
              },
            });
            this.logger.log(`Updated contentHindi for policy: ${policy.title}`);
          }
        }
      }
    } catch (err) {
      this.logger.error(`Error during policy seeding: ${err.message}`);
    }
  }

  async getAllPublishedPolicies() {
    const docs = await this.prisma.policyDocument.findMany({
      include: {
        versions: {
          where: { isPublished: true },
          orderBy: { createdAt: 'desc' },
          take: 1,
        },
      },
      orderBy: { createdAt: 'asc' },
    });

    return docs.map((doc) => {
      const latestPublished = doc.versions[0] || null;
      return {
        id: doc.id,
        type: doc.type,
        title: doc.title,
        description: doc.description,
        isMandatory: doc.isMandatory,
        latestVersion: latestPublished
          ? {
              id: latestPublished.id,
              version: latestPublished.version,
              summary: latestPublished.summary,
              effectiveDate: latestPublished.effectiveDate,
              hasHindi: !!latestPublished.contentHindi,
            }
          : null,
      };
    });
  }

  async getPolicyByType(rawType: string) {
    const normalizedType = rawType.toUpperCase().replace(/-/g, '_') as PolicyType;
    const doc = await this.prisma.policyDocument.findUnique({
      where: { type: normalizedType },
      include: {
        versions: {
          where: { isPublished: true },
          orderBy: { createdAt: 'desc' },
          take: 1,
        },
      },
    });

    if (!doc) {
      throw new NotFoundException(`Policy type '${rawType}' not found`);
    }

    const latest = doc.versions[0];
    if (!latest) {
      throw new NotFoundException(`No published version found for policy '${rawType}'`);
    }

    return {
      documentId: doc.id,
      type: doc.type,
      title: doc.title,
      description: doc.description,
      versionId: latest.id,
      version: latest.version,
      content: latest.content,
      contentHindi: latest.contentHindi,
      summary: latest.summary,
      effectiveDate: latest.effectiveDate,
      changelog: latest.changelog,
    };
  }

  async getPolicyVersions(rawType: string) {
    const normalizedType = rawType.toUpperCase().replace(/-/g, '_') as PolicyType;
    const doc = await this.prisma.policyDocument.findUnique({
      where: { type: normalizedType },
      include: {
        versions: {
          orderBy: { createdAt: 'desc' },
        },
      },
    });

    if (!doc) {
      throw new NotFoundException(`Policy type '${rawType}' not found`);
    }

    return {
      documentId: doc.id,
      type: doc.type,
      title: doc.title,
      versions: doc.versions.map((v) => ({
        id: v.id,
        version: v.version,
        isPublished: v.isPublished,
        effectiveDate: v.effectiveDate,
        summary: v.summary,
        changelog: v.changelog,
        createdAt: v.createdAt,
      })),
    };
  }

  async recordUserAcceptance(
    userId: string,
    policyVersionId: string,
    ipAddress?: string,
    userAgent?: string,
  ) {
    const version = await this.prisma.policyVersion.findUnique({
      where: { id: policyVersionId },
      include: { document: true },
    });

    if (!version) {
      throw new NotFoundException('Policy version not found');
    }

    const acceptance = await this.prisma.userPolicyAcceptance.upsert({
      where: {
        userId_policyVersionId: {
          userId,
          policyVersionId,
        },
      },
      update: {
        acceptedAt: new Date(),
        ipAddress: ipAddress || null,
        userAgent: userAgent || null,
      },
      create: {
        userId,
        policyVersionId,
        ipAddress: ipAddress || null,
        userAgent: userAgent || null,
        acceptedAt: new Date(),
      },
    });

    return {
      message: 'Policy acceptance recorded successfully',
      acceptanceId: acceptance.id,
      policyType: version.document.type,
      version: version.version,
      acceptedAt: acceptance.acceptedAt,
    };
  }

  async getUserAcceptances(userId: string) {
    const acceptances = await this.prisma.userPolicyAcceptance.findMany({
      where: { userId },
      include: {
        policyVersion: {
          include: {
            document: true,
          },
        },
      },
      orderBy: { acceptedAt: 'desc' },
    });

    return acceptances.map((a) => ({
      id: a.id,
      policyType: a.policyVersion.document.type,
      policyTitle: a.policyVersion.document.title,
      versionId: a.policyVersion.id,
      version: a.policyVersion.version,
      acceptedAt: a.acceptedAt,
    }));
  }

  // --- Admin Methods ---

  async adminGetAllPolicies() {
    return this.prisma.policyDocument.findMany({
      include: {
        versions: {
          orderBy: { createdAt: 'desc' },
        },
      },
      orderBy: { createdAt: 'asc' },
    });
  }

  async adminCreateOrUpdatePolicyVersion(dto: CreatePolicyVersionDto, adminId: string) {
    const typeEnum = dto.type.toUpperCase().replace(/-/g, '_') as PolicyType;
    let doc = await this.prisma.policyDocument.findUnique({
      where: { type: typeEnum },
    });

    if (!doc) {
      doc = await this.prisma.policyDocument.create({
        data: {
          type: typeEnum,
          title: dto.type,
          isMandatory: true,
        },
      });
    }

    const version = await this.prisma.policyVersion.upsert({
      where: {
        policyDocumentId_version: {
          policyDocumentId: doc.id,
          version: dto.version,
        },
      },
      update: {
        content: dto.content,
        contentHindi: dto.contentHindi || null,
        summary: dto.summary || null,
        changelog: dto.changelog || null,
        isPublished: dto.isPublished ?? false,
      },
      create: {
        policyDocumentId: doc.id,
        version: dto.version,
        content: dto.content,
        contentHindi: dto.contentHindi || null,
        summary: dto.summary || null,
        changelog: dto.changelog || null,
        isPublished: dto.isPublished ?? false,
      },
    });

    // Audit log
    await this.prisma.policyAuditLog.create({
      data: {
        actorId: adminId,
        action: 'UPSERT_POLICY_VERSION',
        entityType: 'POLICY_VERSION',
        entityId: version.id,
        newState: {
          policyType: doc.type,
          version: version.version,
          isPublished: version.isPublished,
        },
        reason: dto.changelog || 'Admin policy draft update',
      },
    });

    return version;
  }

  async adminPublishPolicyVersion(versionId: string, adminId: string, notes?: string) {
    const version = await this.prisma.policyVersion.findUnique({
      where: { id: versionId },
      include: { document: true },
    });

    if (!version) {
      throw new NotFoundException('Policy version not found');
    }

    const updated = await this.prisma.policyVersion.update({
      where: { id: versionId },
      data: {
        isPublished: true,
        effectiveDate: new Date(),
        changelog: notes || version.changelog,
      },
    });

    await this.prisma.policyAuditLog.create({
      data: {
        actorId: adminId,
        action: 'PUBLISH_POLICY_VERSION',
        entityType: 'POLICY_VERSION',
        entityId: version.id,
        previousState: { isPublished: version.isPublished },
        newState: { isPublished: true, effectiveDate: updated.effectiveDate },
        reason: notes || 'Admin published policy version',
      },
    });

    return updated;
  }
}
